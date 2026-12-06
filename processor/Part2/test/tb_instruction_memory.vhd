library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_instruction_memory is
end entity tb_instruction_memory;

architecture behavioral of tb_instruction_memory is
    component instruction_memory is
        port (
            i_Address     : in  std_logic_vector(31 downto 0);
            o_Instruction : out std_logic_vector(31 downto 0)
        );
    end component;

    signal s_Address     : std_logic_vector(31 downto 0) := (others => '0');
    signal s_Instruction : std_logic_vector(31 downto 0);

begin

    uut : instruction_memory port map (
        i_Address     => s_Address,
        o_Instruction => s_Instruction
    );

    stim_proc : process
    begin
        s_Address <= x"00000000";
        wait for 10 ns;

        s_Address <= x"00000004";
        wait for 10 ns;

        s_Address <= x"00000008";
        wait for 10 ns;

        s_Address <= x"0000000C";
        wait for 10 ns;
        
        s_Address <= x"00000004";
        wait for 10 ns;

        wait;
    end process;

end architecture behavioral;
