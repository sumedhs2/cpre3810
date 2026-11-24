library ieee;
use ieee.std_logic_1164.all;

entity tb_riscv_processor is
end tb_riscv_processor;

architecture testbench of tb_riscv_processor is

    -- Component for the processor
    component riscv_processor is
        port (
            i_CLK : in std_logic;
            i_RST : in std_logic
        );
    end component;

    -- Signals
    signal s_CLK : std_logic := '0';
    signal s_RST : std_logic;

    -- Clock period
    constant CLK_PERIOD : time := 10 ns;

begin

    -- Instantiate the Unit Under Test (UUT)
    uut : riscv_processor
        port map (
            i_CLK => s_CLK,
            i_RST => s_RST
        );

    -- Clock process
    clk_process : process
    begin
        s_CLK <= '0';
        wait for CLK_PERIOD / 2;
        s_CLK <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    -- Stimulus process
    stim_proc: process
    begin
        -- Apply reset
        s_RST <= '1';
        wait for CLK_PERIOD * 2;
        s_RST <= '0';

        -- Let the simulation run for a number of cycles
        wait for CLK_PERIOD * 10;

        -- End the simulation
        wait;
    end process;

end testbench;