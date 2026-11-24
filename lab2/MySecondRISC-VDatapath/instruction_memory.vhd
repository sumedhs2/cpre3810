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

    -- A type for the memory array
    type mem_t is array (0 to 1023) of std_logic_vector(31 downto 0);

    -- Initialize memory with some simple instructions
    signal s_memory : mem_t := (
        0 => x"00500093",  -- addi x1, x0, 5
        1 => x"00A00113",  -- addi x2, x0, 10
        2 => x"002081B3",  -- add x3, x1, x2
        others => x"00000000"
    );

begin
    -- Memory is read-only and combinational
    o_Data <= s_memory(to_integer(unsigned(i_Address(11 downto 2))));
end behavioral;