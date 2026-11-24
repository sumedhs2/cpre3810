library IEEE;
use IEEE.std_logic_1164.all;

entity adder_subtractor is
    generic (
        N : positive := 32
    );
    port (
        i_A        : in  std_logic_vector(N-1 downto 0);
        i_B        : in  std_logic_vector(N-1 downto 0);
        i_nAdd_Sub : in  std_logic;
        o_S        : out std_logic_vector(N-1 downto 0);
        o_Cout     : out std_logic
    );
end adder_subtractor;

architecture structural of adder_subtractor is

    
    component ripple_carry_adder is
        generic (N : positive := 32);
        port (i_A, i_B : in std_logic_vector(N-1 downto 0); i_Cin : in std_logic;
              o_S : out std_logic_vector(N-1 downto 0); o_Cout : out std_logic);
    end component;

    
    component OnesComp is
        generic (N : positive := 32);
        port (i_A : in std_logic_vector(N-1 downto 0); o_Y : out std_logic_vector(N-1 downto 0));
    end component;

    
    component my_mux2t1_N is
        generic (N : integer := 32);
        port (i_D0, i_D1 : in std_logic_vector(N-1 downto 0); i_S : in std_logic;
              o_O : out std_logic_vector(N-1 downto 0));
    end component;

    
    signal s_b_inverted   : std_logic_vector(N-1 downto 0);
    signal s_adder_inputB : std_logic_vector(N-1 downto 0);

begin

    
    Inverter_inst : OnesComp
        generic map (N => N)
        port map (i_A => i_B, o_Y => s_b_inverted);

    
    Mux_inst : my_mux2t1_N
        generic map (N => N)
        port map (
            i_D0 => i_B,
            i_D1 => s_b_inverted,
            i_S  => i_nAdd_Sub,
            o_O  => s_adder_inputB
        );
	
    
    Adder_inst : ripple_carry_adder
        generic map (N => N)
        port map (
            i_A    => i_A,
            i_B    => s_adder_inputB,
            i_Cin  => i_nAdd_Sub,
            o_S    => o_S,
            o_Cout => o_Cout
        );

end structural;
