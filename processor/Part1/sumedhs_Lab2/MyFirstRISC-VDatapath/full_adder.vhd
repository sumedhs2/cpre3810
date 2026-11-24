library IEEE;
use IEEE.std_logic_1164.all;

entity full_adder is
    port (
        i_A    : in  std_logic;
        i_B    : in  std_logic;
        i_Cin  : in  std_logic;
        o_S    : out std_logic;
        o_Cout : out std_logic
    );
end full_adder;

architecture structural of full_adder is


    component xorg2 is
        port (i_A, i_B : in std_logic; o_F : out std_logic);
    end component;
    component andg2 is
        port (i_A, i_B : in std_logic; o_F : out std_logic);
    end component;
    component org2 is
        port (i_A, i_B : in std_logic; o_F : out std_logic);
    end component;

   
    signal s_xor1_out : std_logic;
    signal s_and1_out : std_logic;
    signal s_and2_out : std_logic;

begin

 
    XOR1_inst : xorg2
        port map (i_A => i_A, i_B => i_B, o_F => s_xor1_out);


    XOR2_inst : xorg2
        port map (i_A => s_xor1_out, i_B => i_Cin, o_F => o_S);


    AND1_inst : andg2
        port map (i_A => i_A, i_B => i_B, o_F => s_and1_out);


    AND2_inst : andg2
        port map (i_A => s_xor1_out, i_B => i_Cin, o_F => s_and2_out);


    OR1_inst : org2
        port map (i_A => s_and1_out, i_B => s_and2_out, o_F => o_Cout);

end structural;