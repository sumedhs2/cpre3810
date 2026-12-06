library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;


entity mem is
    generic (
        DATA_WIDTH : natural := 32;
        ADDR_WIDTH : natural := 10

    );
    port (
        clk  : in  std_logic;
        addr : in  std_logic_vector((ADDR_WIDTH-1) downto 0);
        data : in  std_logic_vector((DATA_WIDTH-1) downto 0);
        we   : in  std_logic;
        q    : out std_logic_vector((DATA_WIDTH-1) downto 0)
    );
end entity mem;

architecture behavioral of mem is

    type mem_type is array (0 to 2**ADDR_WIDTH - 1) of std_logic_vector(DATA_WIDTH-1 downto 0);


    signal ram_data : mem_type;

begin

    q <= ram_data(to_integer(unsigned(addr)));

    process(clk)
    begin
        if rising_edge(clk) then
            if we = '1' then
                ram_data(to_integer(unsigned(addr))) <= data;
            end if;
        end if;
    end process;

end architecture behavioral;
