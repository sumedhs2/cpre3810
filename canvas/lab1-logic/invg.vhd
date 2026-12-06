-------------------------------------------------------------------------
-- Joseph Zambreno
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- invg.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation of a 1-input NOT 
-- gate.
--
--
-- NOTES:
-- 8/19/16 by JAZ::Design created.
-- 1/16/19 by H3::Changed name to avoid name conflict with Quartus 
--         primitives.
-------------------------------------------------------------------------


library IEEE;
use IEEE.std_logic_1164.all;


entity OnesComp is
    generic (N : integer := 32 );
    port (
        i_A : in std_logic_vector(N-1 downto 0);
        o_F : out std_logic_vector(N-1 downto 0)
    );
end OnesComp;

architecture structural of OnesComp is


    component invg is
        port(i_A : in std_logic;
             o_F : out std_logic);
    end component;

begin

    G_OnesComp_Bits: for i in 0 to N-1 generate
        U_invg: invg
        port map (
            i_A => i_A(i),
            o_F => o_F(i)
        );
    end generate;

end structural;
