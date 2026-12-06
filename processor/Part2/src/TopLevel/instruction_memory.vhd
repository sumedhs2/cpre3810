library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity instruction_memory is
    port (
        i_Address : in  std_logic_vector(31 downto 0);
        o_Data    : out std_logic_vector(31 downto 0)
    );
end instruction_memory;

architecture behavioral of instruction_memory is

    type mem_t is array (0 to 1023) of std_logic_vector(31 downto 0);


    signal s_memory : mem_t;

begin

    o_Data <= s_memory(to_integer(unsigned(i_Address(11 downto 2))));

end behavioral;
