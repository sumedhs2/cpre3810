library IEEE;
use IEEE.std_logic_1164.all;

entity FullAdder is
    port (
        i_A, i_B, i_Cin : in std_logic;
        o_S, o_Cout : out std_logic
    );
end FullAdder;

architecture structural of FullAdder is

    signal s_sum_ab, s_cout_ab, s_cout_cin : std_logic;


    component andg2 is
        port(i_A, i_B : in std_logic; o_F : out std_logic);
    end component;

    component org2 is
        port(i_A, i_B : in std_logic; o_F : out std_logic);
    end component;

    component xorg2 is
        port(i_A, i_B : in std_logic; o_F : out std_logic);
    end component;

begin

    XOR1: xorg2 port map(i_A => i_A, i_B => i_B, o_F => s_sum_ab);
    AND1: andg2 port map(i_A => i_A, i_B => i_B, o_F => s_cout_ab);

 
    XOR2: xorg2 port map(i_A => s_sum_ab, i_B => i_Cin, o_F => o_S);
    AND2: andg2 port map(i_A => s_sum_ab, i_B => i_Cin, o_F => s_cout_cin);

    OR1: org2 port map(i_A => s_cout_ab, i_B => s_cout_cin, o_F => o_Cout);

end structural;