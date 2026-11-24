library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_Register_N is
end entity tb_Register_N;

architecture testbench of tb_Register_N is 
	component Register_N is 
		generic( N: integer:=32);
		port(i_CLK : in std_logic;
		     i_RST: in std_logic;
		     i_WE : in std_logic;
		     i_D : in std_logic_vector(N-1 downto 0);
		     o_Q : out std_logic_vector(N-1 downto 0));
	end component Register_N;
	
	constant N_B: integer := 32;
	constant CLK_P: time :=50 ns;
	
	signal s_i_CLK : std_logic:='0';
	signal s_i_RST : std_logic;
	signal s_i_WE : std_logic;
	signal s_i_D : std_logic_vector(N_B-1 downto 0);
	signal s_o_Q : std_logic_vector(N_B-1 downto 0);
	
	begin
		DUT0:Register_N
			generic MAP(N=>N_B)
			port MAP(i_CLK => s_i_CLK,
				 i_RST => s_i_RST,
				 i_WE => s_i_WE,
				 i_D => s_i_D,
				 o_Q => s_o_Q);
				 
			
			CLK_PR : PROCESS
				begin 
					s_i_CLK <= '0';
					wait for CLK_P;
					s_i_CLK <= '1';
					wait for CLK_P;
				end PROCESS CLK_PR;
			
			TEST_PR : PROCESS
				begin
					s_i_RST <= '1';
					s_i_WE <='0';
					s_i_D <= (others=> '0');
					wait for CLK_P *2;
					s_i_RST <='0';
					wait for CLK_P*2;
					
					--test 1
					
					s_i_D <=x"AAAAAAAA";
					wait for CLK_P*2;
					--test 2
					
					s_i_WE <= '1';
					s_i_D <=x"DEADBEEF";	
					wait for CLK_P*2;
					
					--test 3
					s_i_WE <= '0';
					s_i_D <=x"34512367";
					wait for CLK_P*2;
					
					--test 4
					
				
					s_i_WE <= '1';
					s_i_D <=x"CAB12345";
					wait for CLK_P*2;
					
					
				wait;
			end PROCESS TEST_PR;
	end architecture testbench;
					
					
					
					
					
					
					
					
					
							 
				 
