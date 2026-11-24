library IEEE;
use IEEE.std_logic_1164.all;

entity zero_detector_32 is
    generic (N : integer := 32);
    port (
        i_A : in  std_logic_vector(N-1 downto 0);
        o_Z : out std_logic
    );
end entity zero_detector_32;

architecture behavioral of zero_detector_32 is
begin
    -- Implements a 32-input NOR gate.
    -- o_Z is '1' if and only if all bits in i_A are '0'.
    o_Z <= '1' when i_A = (i_A'range => '0') else '0';
end architecture behavioral;