library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity sltu_32 is
    generic (N : integer := 32);
    port (
        i_A : in  std_logic_vector(N-1 downto 0);
        i_B : in  std_logic_vector(N-1 downto 0);
        o_F : out std_logic_vector(N-1 downto 0)
    );
end entity sltu_32;

architecture behavioral of sltu_32 is
begin
    -- Set result(0) to 1 if A < B (unsigned), 0 otherwise.
    o_F(N-1 downto 1) <= (others => '0');
    o_F(0) <= '1' when unsigned(i_A) < unsigned(i_B) else '0';
end architecture behavioral;
