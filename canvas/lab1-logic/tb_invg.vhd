library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;


entity tb_OnesComp is
end tb_OnesComp;

architecture testbench_arch of tb_OnesComp is



    component OnesComp is
        generic (N : integer:= 16);
        port (
            i_A : in std_logic_vector(N-1 downto 0);
            o_F : out std_logic_vector(N-1 downto 0)
        );
    end component;

    signal s_i_A : std_logic_vector(N-1 downto 0);
    signal s_o_F : std_logic_vector(N-1 downto 0);

begin

    DUT: OnesComp

    port map (
        i_A => s_i_A,
        o_F => s_o_F
    );

    process
    begin
       
        s_i_A <= (others => '0');
        wait for 10 ns;


        s_i_A <= (others => '1');
        wait for 10 ns;



        s_i_A <= x"AAAAAAAA";
        wait for 10 ns;


        s_i_A <= x"46750A0A";
        wait for 10 ns;



        wait;
    end process;

end testbench_arch;