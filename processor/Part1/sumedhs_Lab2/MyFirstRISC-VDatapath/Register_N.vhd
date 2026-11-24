library IEEE;
use IEEE.std_logic_1164.all;

entity Register_N is
	generic( N: integer:=32);
	port(i_CLK : in std_logic;
	     i_RST: in std_logic;
	     i_WE : in std_logic;
	     i_D : in std_logic_vector(N-1 downto 0);
	     o_Q : out std_logic_vector(N-1 downto 0));
end Register_N;
architecture structural of Register_N is
	component dffg is

		  port(i_CLK        : in std_logic;     -- Clock input
		       i_RST        : in std_logic;     -- Reset input
		       i_WE         : in std_logic;     -- Write enable input
		       i_D          : in std_logic;     -- Data value input
		       o_Q          : out std_logic);   -- Data value output

	end component dffg;
begin

	register_gen : for i in 0 to n-1 generate
		
		
		ff_inst : dffg		port MAP(i_CLK=>i_CLK,
					 i_RST=> i_RST,
					 i_WE=>i_WE,
					 i_D=>i_D(i),
					 o_Q => o_Q(i));
			end generate register_gen;
end architecture structural; 
