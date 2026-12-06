
-- mux2t1_N.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation of a 2 bit wide 2:1
-- mux using structural VHDL, generics, and generate statements.
--
--
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity my_mux2t1 is 
	
	port(i_D1,i_D0 : in std_logic;
		i_S : in std_logic;
		o_O : out std_logic);
end my_mux2t1;
architecture mux2t1 of my_mux2t1 is 
begin 
	o_O <= i_D1 when (i_S = '1') else
		i_D0 when (i_S ='0') else
		'0';
end mux2t1;
