
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;



entity tb_mux2t1_N is
end tb_mux2t1_N;

architecture testbench_arch of tb_mux2t1_N is


    constant N_BITS : integer := 16;


    component my_mux2t1_N is
        generic(N : integer);
        port(i_S  : in std_logic;
             i_D0 : in std_logic_vector(N-1 downto 0);
             i_D1 : in std_logic_vector(N-1 downto 0);
             o_O  : out std_logic_vector(N-1 downto 0));
    end component;

    signal s_i_S  : std_logic;
    signal s_i_D0 : std_logic_vector(N_BITS-1 downto 0);
    signal s_i_D1 : std_logic_vector(N_BITS-1 downto 0);
    signal s_o_O  : std_logic_vector(N_BITS-1 downto 0);

begin


    DUT: my_mux2t1_N
    generic map (
        N => N_BITS
    )
    port map (
        i_S  => s_i_S,
        i_D0 => s_i_D0,
        i_D1 => s_i_D1,
        o_O  => s_o_O
    );

    process
    begin

        s_i_S <= '0';
        s_i_D0 <= x"AAAA";
        s_i_D1 <= x"FFFF";
        wait for 10 ns; 
		
        s_i_S <= '1';
        s_i_D0 <= x"5555";
        s_i_D1 <= x"0000"; 
        wait for 10 ns;

        s_i_S <= '0';
        s_i_D0 <= x"F0F0";
        s_i_D1 <= x"0F0F";
        wait for 10 ns;
		
        wait;
    end process;
end testbench_arch;
