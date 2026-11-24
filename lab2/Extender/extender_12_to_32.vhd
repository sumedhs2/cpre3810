-- File: extender.vhd
-- Description: A 12-to-32 bit extender for RISC-V immediates.
--              Can perform both sign and zero extension.

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity extender_12_to_32 is
    port (
        -- Input: A 12-bit value to be extended
        data_in : in std_logic_vector(11 downto 0);

        -- Control Signal:
        -- '1' -> Sign Extend
        -- '0' -> Zero Extend
        sign_ext : in std_logic;

        -- Output: The extended 32-bit value
        data_out : out std_logic_vector(31 downto 0)
    );
end extender_12_to_32;

architecture behavioral of extender_12_to_32 is
begin

    -- This is a purely combinational process.
    -- The output changes immediately when an input changes.
    extender_process : process(data_in, sign_ext)
    begin
        if sign_ext = '1' then
            -- SIGN EXTENSION:
            -- The most significant bit (MSB) of the input data_in(11) is
            -- replicated across all the new upper bits (31 down to 12).
            -- The original 12 bits are appended.
            data_out <= std_logic_vector(resize(signed(data_in), data_out'length));
        else
            -- ZERO EXTENSION:
            -- The new upper bits (31 down to 12) are all filled with '0'.
            -- The original 12 bits are appended.
            data_out <= std_logic_vector(resize(unsigned(data_in), data_out'length));
        end if;
    end process;

    -- Alternative Concurrent Implementation (more concise):
    -- with sign_ext select
    --     data_out <= ((31 downto 12 => data_in(11)) & data_in) when '1',      -- Sign Extend
    --                 ((31 downto 12 => '0') & data_in)         when others;   -- Zero Extend

end behavioral;
