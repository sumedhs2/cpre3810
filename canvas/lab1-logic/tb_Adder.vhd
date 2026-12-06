library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;



entity Adder_tb is
end Adder_tb;

architecture testbench_arch of Adder_tb is


    constant N_BITS : integer := 32;


    component my_Adder is
        generic (
            N : integer
        );
        port (
            i_A : in std_logic_vector(N-1 downto 0);
            i_B : in std_logic_vector(N-1 downto 0);
            i_Cin : in std_logic;
            o_S : out std_logic_vector(N-1 downto 0);
            o_Cout : out std_logic
        );
    end component;

    signal s_i_A : std_logic_vector(N_BITS-1 downto 0);
    signal s_i_B : std_logic_vector(N_BITS-1 downto 0);
    signal s_i_Cin : std_logic;
    signal s_o_S : std_logic_vector(N_BITS-1 downto 0);
    signal s_o_Cout : std_logic;

begin


    DUT: my_Adder
    generic map (
        N => N_BITS
    )
    port map (
        i_A => s_i_A,
        i_B => s_i_B,
        i_Cin => s_i_Cin,
        o_S => s_o_S,
        o_Cout => s_o_Cout
    );

  
    process
    begin
        -- Test Case 1: 10 + 5
        s_i_A <= std_logic_vector(to_unsigned(10, N_BITS));
        s_i_B <= std_logic_vector(to_unsigned(5, N_BITS));
        s_i_Cin <= '0';
		-- Sum should be 15 ie F in hex
        wait for 10 ns;

        -- Test Case 2: (2^32 - 1) + 1 
        s_i_A <= (others => '1');
        s_i_B <= std_logic_vector(to_unsigned(1, N_BITS));
        s_i_Cin <= '0';
		-- Sum should be 0, cout should be 1.
        wait for 10 ns;

     

        wait;
    end process;
end testbench_arch;