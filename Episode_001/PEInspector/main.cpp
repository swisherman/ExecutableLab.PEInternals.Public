#include <cstdint>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <iomanip>
#include <sstream>
#include <stdexcept>
#include <vector>
#include <string>

class Bytes {
    std::vector<unsigned char> data;
public:
    explicit Bytes(const std::filesystem::path& path) {
        std::ifstream in(path, std::ios::binary | std::ios::ate);
        if (!in) throw std::runtime_error("Cannot open file");
        const auto n = in.tellg();
        if (n < 0 || n > 64 * 1024 * 1024) throw std::runtime_error("File exceeds educational 64 MiB limit or size unavailable");
        data.resize(static_cast<std::size_t>(n));
        in.seekg(0);
        if (!in.read(reinterpret_cast<char*>(data.data()), n)) throw std::runtime_error("Cannot read file");
    }
    std::size_t size() const { return data.size(); }
    void require(std::size_t p, std::size_t n) const {
        if (p > size() || n > size()-p) throw std::runtime_error("Truncated structure");
    }
    std::uint64_t read(std::size_t p, unsigned n) const {
        require(p,n); std::uint64_t v=0;
        for(unsigned i=0;i<n;++i) v |= std::uint64_t(data[p+i]) << (8*i);
        return v;
    }
    std::string name(std::size_t p) const {
        require(p,8); std::string s;
        for(unsigned i=0;i<8 && data[p+i];++i) {
            auto c=data[p+i]; s+= c>=32 && c<=126 ? static_cast<char>(c) : '?';
        }
        return s;
    }
};
std::string hex(std::uint64_t n, int width=0) {
    std::ostringstream s; s << "0x" << std::uppercase << std::hex << std::setfill('0') << std::setw(width) << n; return s.str();
}
void inspect(const Bytes& b, std::ostream& out) {
    b.require(0,64);
    if(b.read(0,2)!=0x5A4D) throw std::runtime_error("Invalid MZ signature");
    const auto pe=static_cast<std::size_t>(b.read(0x3C,4));
    if(pe<64) throw std::runtime_error("Invalid e_lfanew");
    b.require(pe,24);
    if(b.read(pe,4)!=0x4550) throw std::runtime_error("Invalid PE signature");
    const auto coff=pe+4, opt=coff+20;
    const auto machine=b.read(coff,2), count=b.read(coff+2,2), optSize=b.read(coff+16,2);
    b.require(opt,static_cast<std::size_t>(optSize));
    if(optSize<2) throw std::runtime_error("Missing optional header");
    const auto magic=b.read(opt,2);
    if(magic!=0x10B && magic!=0x20B) throw std::runtime_error("Unsupported optional header magic");
    const bool plus=magic==0x20B;
    const unsigned fixed=plus?112:96;
    if(optSize<fixed) throw std::runtime_error("Truncated optional header");
    const auto dirs=b.read(opt+fixed-4,4);
    if(dirs>(optSize-fixed)/8) throw std::runtime_error("Truncated data directories");
    if(count==0 || count>96) throw std::runtime_error("Invalid section count");
    const auto table=opt+static_cast<std::size_t>(optSize);
    b.require(table,static_cast<std::size_t>(count)*40);
    const auto headers=b.read(opt+60,4);
    if(headers<table+count*40 || headers>b.size()) throw std::runtime_error("Invalid SizeOfHeaders");
    for(std::size_t i=0;i<count;++i) {
        const auto p=table+i*40; const auto raw=b.read(p+20,4), size=b.read(p+16,4);
        if(size) b.require(static_cast<std::size_t>(raw),static_cast<std::size_t>(size));
    }
    const char* arch=machine==0x14C?"x86":machine==0x8664?"x64":machine==0xAA64?"ARM64":"Other";
    out << "FileSize: " << b.size() << '\n'
        << "DOSSignature: MZ\nPEOffset: " << hex(pe) << '\n'
        << "PESignature: 50 45 00 00\nMachine: " << hex(machine,4) << '\n'
        << "Architecture: " << arch << '\n'
        << "Magic: " << hex(magic,4) << "\nFormat: " << (plus?"PE32+":"PE32") << '\n'
        << "NumberOfSections: " << count << "\nOptionalHeaderSize: " << optSize << '\n'
        << "OptionalHeaderOffset: " << hex(opt) << "\nSectionTableOffset: " << hex(table) << '\n'
        << "ImageBase: " << hex(b.read(opt+(plus?24:28),plus?8:4)) << '\n'
        << "BaseOfData: " << (plus?"Not present":hex(b.read(opt+24,4))) << '\n'
        << "EntryPointRVA: " << hex(b.read(opt+16,4)) << '\n'
        << "SectionAlignment: " << b.read(opt+32,4) << "\nFileAlignment: " << b.read(opt+36,4) << '\n'
        << "SizeOfImage: " << b.read(opt+56,4) << "\nSizeOfHeaders: " << headers << '\n';
    out << "Sections: ";
    for(std::size_t i=0;i<count;++i) out << (i?", ":"") << b.name(table+i*40);
    out << '\n';
    for(std::size_t i=0;i<count;++i) {
        const auto p=table+i*40;
        out << "  " << b.name(p) << " RVA=" << hex(b.read(p+12,4))
            << " VirtualSize=" << hex(b.read(p+8,4)) << " RawOffset=" << hex(b.read(p+20,4))
            << " RawSize=" << hex(b.read(p+16,4)) << " Characteristics=" << hex(b.read(p+36,4),8) << '\n';
    }
}
int main(int argc,char** argv) {
    if(argc!=2) { std::cerr << "Usage: PEInspector <executable-path>\n"; return 2; }
    try { Bytes b(argv[1]); inspect(b,std::cout); return 0; }
    catch(const std::exception& e) { std::cerr << "Error: " << e.what() << '\n'; return 1; }
}
