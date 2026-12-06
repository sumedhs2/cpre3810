
library IEEE;
use IEEE.std_logic_1164.all;

entity OnesComp is
    generic (
        N : positive := 32 
    );
    port (
        i_A : in  std_logic_vector(N-1 downto 0);
        o_Y : out std_logic_vector(N-1 downto 0)
    );
end OnesComp;

architecture structural of OnesComp is

  
    component invg is
        port (
            i_A : in  std_logic;
            o_Y : out std_logic
        );
    end component;

begin

   
    G_Ones_Complementor : for i in 0 to N-1 generate
       
        U_invg_i : invg
            port map (
                i_A => i_A(i),
                o_Y => o_Y(i)
            );
    end generate G_Ones_Complementor;

end structural;