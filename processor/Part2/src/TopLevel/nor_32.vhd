library IEEE;
use IEEE.std_logic_1164.all;
-- Do not worry about this. I will remove this from the Project.
-- Risc-v doesn't have a nor instruction. 
-- Its just to meet my high level design sketch
entity nor_32 is
    generic (N : integer := 32);
    port (
        i_A : in  std_logic_vector(N-1 downto 0);
        i_B : in  std_logic_vector(N-1 downto 0);
        o_F : out std_logic_vector(N-1 downto 0)
    );
end entity nor_32;

architecture structural of nor_32 is
    component org2 is
        port(i_A : in std_logic;
             i_B : in std_logic;
             o_F : out std_logic);
    end component;
    
    component invg is
        port(i_A : in std_logic;
             o_Y : out std_logic);
    end component;
    
    signal s_or_out : std_logic_vector(N-1 downto 0);
begin

    G_NBit_OR: for i in 0 to N-1 generate
        OR_inst: org2
            port map (i_A => i_A(i), i_B => i_B(i), o_F => s_or_out(i));
    end generate G_NBit_OR;
    

    G_NBit_INV: for i in 0 to N-1 generate
        INV_inst: invg
            port map (i_A => s_or_out(i), o_Y => o_F(i));
    end generate G_NBit_INV;
end architecture structural;