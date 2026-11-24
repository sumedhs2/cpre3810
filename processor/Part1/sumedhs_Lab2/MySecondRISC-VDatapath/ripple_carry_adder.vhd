library IEEE;
use IEEE.std_logic_1164.all;

entity ripple_carry_adder is
    generic (
        N : positive := 32
    );
    port (
        i_A    : in  std_logic_vector(N-1 downto 0);
        i_B    : in  std_logic_vector(N-1 downto 0);
        i_Cin  : in  std_logic;
        o_S    : out std_logic_vector(N-1 downto 0);
        o_Cout : out std_logic
    );
end ripple_carry_adder;

architecture structural of ripple_carry_adder is

    component full_adder is
        port (
            i_A    : in  std_logic;
            i_B    : in  std_logic;
            i_Cin  : in  std_logic;
            o_S    : out std_logic;
            o_Cout : out std_logic
        );
    end component;

    
    
    signal s_carry_chain : std_logic_vector(N downto 0);

begin

    
    s_carry_chain(0) <= i_Cin;
    
    
    o_Cout <= s_carry_chain(N);

    
    G_Adder_Stages : for i in 0 to N-1 generate
    
        FA_inst : full_adder
            port map (
                i_A    => i_A(i),
                i_B    => i_B(i),
                i_Cin  => s_carry_chain(i),
                o_S    => o_S(i),
                o_Cout => s_carry_chain(i+1)
            );
            
    end generate G_Adder_Stages;

end structural;