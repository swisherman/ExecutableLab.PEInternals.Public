"""Read-only inspection of the PE headers in our teaching binaries."""
import struct, sys
from pathlib import Path

def inspect(path):
    data = Path(path).read_bytes()
    def read(fmt, off):
        return struct.unpack_from('<' + fmt, data, off)[0]
    if data[:2] != b'MZ': raise ValueError('Missing MZ')
    pe = read('I', 0x3c)
    if data[pe:pe+4] != b'PE\0\0': raise ValueError('Missing PE signature')
    coff, opt = pe+4, pe+24
    machine, size, magic = read('H',coff), read('H',coff+16), read('H',opt)
    if magic not in (0x10b, 0x20b): raise ValueError('Unknown optional header')
    plus = magic == 0x20b
    if size < (112 if plus else 96) or opt+size > len(data): raise ValueError('Truncated optional header')
    return {'Machine':hex(machine),'Magic':hex(magic),'Format':'PE32+' if plus else 'PE32',
            'SizeOfOptionalHeader':size,'AddressOfEntryPoint':hex(read('I',opt+16)),
            'BaseOfData':None if plus else hex(read('I',opt+24)),
            'ImageBase':hex(read('Q' if plus else 'I',opt+(24 if plus else 28))),
            'SizeOfStackReserve':read('Q' if plus else 'I',opt+72),
            'NumberOfRvaAndSizes':read('I',opt+(108 if plus else 92))}
if __name__ == '__main__':
    for path in sys.argv[1:]:
        print(Path(path).name)
        for key,value in inspect(path).items(): print(f'  {key}: {value}')
