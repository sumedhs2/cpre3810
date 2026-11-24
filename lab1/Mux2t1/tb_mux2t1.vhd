library IEEE;
use IEEE.std_logic_1164.all;

entity tb_mux2t1 is 
end tb_mux2t1;

architecture test of tb_mux2t1 is 
component my_mux2t1 is 
	port( i_D0 : in std_logic;
		i_D1 : in std_logic;
		i_S : in std_logic;
		o_O : out std_logic);
end component;

signal S_i_D0,S_i_D1,S_i_S,S_o_O : std_logic;

begin
	DUT0: my_mux2t1
	port map (
			i_D0 => S_i_D0,
			i_D1 => S_i_D1,
			i_S => S_i_S,
			o_O => S_o_O);
P_Test_Cases: process
begin
	--Test Case 1:
	S_i_D0 <= '1';
	S_i_D1 <= '0';
	S_i_S <= '0';
	wait for 10 ns; --Expect o_O to be 1

	--Test Case 2:
	S_i_D0 <= '1';
	S_i_D1 <= '0';
	S_i_S <= '1';
	wait for 10 ns ; --Expect o_O to be 0

	--Test Case 3:
	S_i_D0 <= '0';
	S_i_D1 <= '1';
	S_i_S <= '0';
	wait for 10 ns; -- Expect o_O to be 0

	--Test Case 4:
	S_i_D0 <= '1';
	S_i_D1 <= '1';
	S_i_S <= '1';
	wait for 10 ns; -- Expect o_O to be 1
	
	--Test Case 5:
	S_i_D0 <= '0';
	S_i_D1 <= '0';
	S_i_S <= '0';
	wait for 10 ns; -- Expect o_O to be o

	--Test Case 6:
	S_i_S <= '0';
	wait for 10 ns;
wait;
end process;
end test;
