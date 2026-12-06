library IEEE;
use IEEE.std_logic_1164.all;

entity and_32 is
    generic (N : integer := 32);
    port (
        i_A : in  std_logic_vector(N-1 downto 0);
        i_B : in  std_logic_vector(N-1 downto 0);
        o_F : out std_logic_vector(N-1 downto 0)
    );
end entity and_32;

architecture structural of and_32 is
    component andg2 is
        port(i_A : in std_logic;
             i_B : in std_logic;
             o_F : out std_logic);
    end component;
begin
    G_NBit_AND: for i in 0 to N-1 generate
        AND_inst: andg2
            port map (i_A => i_A(i), i_B => i_B(i), o_F => o_F(i));
    end generate G_NBit_AND;
end architecture structural;