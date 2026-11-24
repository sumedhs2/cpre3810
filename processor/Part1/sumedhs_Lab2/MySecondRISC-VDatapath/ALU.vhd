library IEEE;
use IEEE.std_logic_1164.all;

entity ALU is
    generic (N : integer := 32);
    port (
        i_A        : in  std_logic_vector(N-1 downto 0);
        i_B        : in  std_logic_vector(N-1 downto 0);
        i_Imm      : in  std_logic_vector(N-1 downto 0);
        i_nAdd_Sub : in  std_logic;
        i_ALUSrc   : in  std_logic;
        o_Result   : out std_logic_vector(N-1 downto 0)
    );
end entity ALU;

architecture structural of ALU is
    component my_mux2t1_N is
		generic(N : integer := 32);
		port(i_S : in std_logic;
				i_D0 : in std_logic_vector(N-1 downto 0);
				i_D1 : in std_logic_vector(N-1 downto 0);
				o_O : out std_logic_vector(N-1 downto 0));
	end component;
    component adder_subtractor is 
		generic (N : positive := 32);
		port (i_A, i_B : in std_logic_vector(N-1 downto 0);
				i_nAdd_Sub : in std_logic; o_S : out std_logic_vector(N-1 downto 0);
				o_Cout : out std_logic);
	end component;
    signal s_adder_B_input : std_logic_vector(N-1 downto 0);
    signal s_unused_cout   : std_logic;
begin

    ALUSrc_Mux_inst: my_mux2t1_N
        port map (i_S => i_ALUSrc, 
					i_D0 => i_B, 
					i_D1 => i_Imm,
					o_O => s_adder_B_input);


    AddSub_inst: adder_subtractor
        port map (i_A => i_A, 
				i_B => s_adder_B_input,
				i_nAdd_Sub => i_nAdd_Sub,
				o_S => o_Result,
				o_Cout => s_unused_cout);
end architecture structural;