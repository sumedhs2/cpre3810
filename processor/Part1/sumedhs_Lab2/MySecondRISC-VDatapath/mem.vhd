library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity mem is
    generic
    (
        DATA_WIDTH   : natural := 32;
        ADDR_WIDTH   : natural := 10;
 
        MEM_INIT_FILE : string  := "dmem.hex" -- I got tired of my hex file being read only or whatever questa decided to cook me with.
    );
    port
    (
        clk     : in std_logic;
        addr    : in std_logic_vector((ADDR_WIDTH-1) downto 0);
        data    : in std_logic_vector((DATA_WIDTH-1) downto 0);
        we      : in std_logic := '1';
        q       : out std_logic_vector((DATA_WIDTH -1) downto 0)
    );
end mem;

architecture rtl of mem is

    subtype word_t is std_logic_vector((DATA_WIDTH-1) downto 0);
    type memory_t is array(0 to 2**ADDR_WIDTH - 1) of word_t;

    impure function init_ram_from_hex(file_name : in string) return memory_t is
        file hex_file       : text open read_mode is file_name;
        variable hex_line   : line;
        variable ram_content: memory_t := (others => (others => '0'));
        variable i          : natural := 0;
    begin
        while not endfile(hex_file) loop
            readline(hex_file, hex_line);
				(hex_line, ram_content(i));
            i := i + 1;
        end loop;
        return ram_content;
    end function;


    signal ram : memory_t := init_ram_from_hex(MEM_INIT_FILE);

begin

    process(clk)
    begin
        if rising_edge(clk) then
            if (we = '1') then
         
                ram(to_integer(unsigned(addr(ADDR_WIDTH-1 downto 2)))) <= data;
                
            end if;

     
            q <= ram(to_integer(unsigned(addr(ADDR_WIDTH-1 downto 2))));
        end if;
    end process;

end rtl;