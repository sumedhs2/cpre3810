library IEEE;
use IEEE.std_logic_1164.all;

entity tb_reg_IF_ID is
end entity tb_reg_IF_ID;

architecture behavioral of tb_reg_IF_ID is

    component reg_IF_ID is
        port (
            i_CLK, i_RST : in std_logic;
            i_Flush      : in std_logic;
            i_Stall      : in std_logic;
            i_PC, i_PC4, i_Inst : in std_logic_vector(31 downto 0);
            o_PC, o_PC4, o_Inst : out std_logic_vector(31 downto 0)
        );
    end component;

    signal s_CLK, s_RST, s_Flush, s_Stall : std_logic := '0';
    signal s_i_PC, s_i_PC4, s_i_Inst : std_logic_vector(31 downto 0) := (others => '0');
    signal s_o_PC, s_o_PC4, s_o_Inst : std_logic_vector(31 downto 0);

    constant c_CLK_PERIOD : time := 10 ns;

begin

    uut: reg_IF_ID
        port map (
            i_CLK => s_CLK, i_RST => s_RST,
            i_Flush => s_Flush, i_Stall => s_Stall,
            i_PC => s_i_PC, i_PC4 => s_i_PC4, i_Inst => s_i_Inst,
            o_PC => s_o_PC, o_PC4 => s_o_PC4, o_Inst => s_o_Inst
        );

    clk_proc: process
    begin
        s_CLK <= '0'; wait for c_CLK_PERIOD/2;
        s_CLK <= '1'; wait for c_CLK_PERIOD/2;
    end process;

    stim_proc: process
    begin
        -- Reset
        s_RST <= '1';
        wait for c_CLK_PERIOD;
        s_RST <= '0';
        
        -- 1. Normal Flow
        s_i_PC <= x"00400000"; s_i_Inst <= x"AAAAAAAA";
        wait for c_CLK_PERIOD;
        -- output should be x"AAAAAAAA"

        -- 2. Test Stall (Input changes, output should hold previous)
        s_Stall <= '1';
        s_i_PC <= x"00400004"; s_i_Inst <= x"BBBBBBBB";
        wait for c_CLK_PERIOD;
        -- output should still be x"AAAAAAAA"

        -- 3. Release Stall
        s_Stall <= '0';
        wait for c_CLK_PERIOD;
        -- output should update to x"BBBBBBBB"

        -- 4. Test Flush (Output should become NOP: x00000013)
        s_Flush <= '1';
        wait for c_CLK_PERIOD;
        s_Flush <= '0';
        
        wait;
    end process;

end behavioral;