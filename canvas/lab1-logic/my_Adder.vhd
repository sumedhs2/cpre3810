library IEEE;
use IEEE.std_logic_1164.all;

entity my_Adder is
    generic (
        N : integer := 32 -- Default to 32 bits
    );
    port (
        i_A, i_B : in std_logic_vector(N-1 downto 0);
        i_Cin    : in std_logic;
        o_S      : out std_logic_vector(N-1 downto 0);
        o_Cout   : out std_logic
    );
end my_Adder;

architecture structural of my_Adder is
 
    signal s_C : std_logic_vector(N downto 0);


    component FullAdder is
        port (
            i_A, i_B, i_Cin : in std_logic;
            o_S, o_Cout : out std_logic
        );
    end component;

begin

    s_C(0) <= i_Cin;


    G_RCA: for i in 0 to N-1 generate
        FA_i: FullAdder port map (
            i_A   => i_A(i),
            i_B   => i_B(i),
            i_Cin => s_C(i),
            o_S   => o_S(i),
            o_Cout => s_C(i+1)
        );
    end generate G_RCA;


    o_Cout <= s_C(N);

end structural;