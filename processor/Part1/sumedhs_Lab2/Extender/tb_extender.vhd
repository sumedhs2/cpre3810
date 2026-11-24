-- File: tb_extender.vhd
-- Description: Testbench for the 12-to-32 bit extender component.

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb_extender is
end tb_extender;

architecture test of tb_extender is

    -- Component declaration for the Unit Under Test (UUT)
    component extender_12_to_32 is
        port (
            data_in  : in std_logic_vector(11 downto 0);
            sign_ext : in std_logic;
            data_out : out std_logic_vector(31 downto 0)
        );
    end component;

    -- Signals to connect to the UUT
    signal s_data_in  : std_logic_vector(11 downto 0);
    signal s_sign_ext : std_logic;
    signal s_data_out : std_logic_vector(31 downto 0);

    -- Testbench constants
    constant C_DELAY : time := 20 ns;

begin

    -- Instantiate the UUT
    uut_extender : extender_12_to_32
        port map (
            data_in  => s_data_in,
            sign_ext => s_sign_ext,
            data_out => s_data_out
        );

    -- Stimulus process to drive the test cases
    stim_process : process
    begin
        report "Starting Extender Testbench...";
        wait for C_DELAY;

        -- === Test Case 1: Zero Extension ===
        report "--- Testing Zero Extension (sign_ext = '0') ---";
        s_sign_ext <= '0';

        -- Test with a positive number (MSB = 0)
        report "Input: 0x7FF (positive)";
        s_data_in <= x"7FF";
        wait for C_DELAY;
        -- Expected output: 0x000007FF
        assert s_data_out = x"000007FF" report "ZERO EXT POSITIVE FAILED!" severity error;

        -- Test with a 'negative' number (MSB = 1)
        report "Input: 0x800 (negative)";
        s_data_in <= x"800";
        wait for C_DELAY;
        -- Expected output: 0x00000800
        assert s_data_out = x"00000800" report "ZERO EXT NEGATIVE FAILED!" severity error;
        
        -- === Test Case 2: Sign Extension ===
        report "--- Testing Sign Extension (sign_ext = '1') ---";
        s_sign_ext <= '1';

        -- Test with a positive number (MSB = 0)
        report "Input: 0x7FF (positive)";
        s_data_in <= x"7FF";
        wait for C_DELAY;
        -- Expected output: 0x000007FF
        assert s_data_out = x"000007FF" report "SIGN EXT POSITIVE FAILED!" severity error;

        -- Test with a negative number (MSB = 1)
        report "Input: 0x800 (negative)";
        s_data_in <= x"800";
        wait for C_DELAY;
        -- Expected output: 0xFFFFF800
        assert s_data_out = x"FFFFF800" report "SIGN EXT NEGATIVE FAILED!" severity error;

        -- Test with -1 (all ones)
        report "Input: 0xFFF (-1)";
        s_data_in <= x"FFF";
        wait for C_DELAY;
        -- Expected output: 0xFFFFFFFF
        assert s_data_out = x"FFFFFFFF" report "SIGN EXT -1 FAILED!" severity error;


        report "Testbench finished successfully.";
        -- Halt the simulation
        wait;
    end process;

end test;
