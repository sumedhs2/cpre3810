library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Fetch_Logic is
    generic (
        DATA_WIDTH : integer := 32
    );
    port (
        i_CLK                  : in  std_logic;
        i_RST                  : in  std_logic;
        i_Take_Branch          : in  std_logic;
        i_Branch_Target_Addr   : in  std_logic_vector(DATA_WIDTH-1 downto 0);
        o_PC                   : out std_logic_vector(DATA_WIDTH-1 downto 0);
        o_PC_plus_4            : out std_logic_vector(DATA_WIDTH-1 downto 0)
    );
end Fetch_Logic;

architecture rtl of Fetch_Logic is

    signal s_PC        : std_logic_vector(DATA_WIDTH-1 downto 0) := (others => '0');
    signal s_Next_PC   : std_logic_vector(DATA_WIDTH-1 downto 0);
begin

    -- Compute PC + 4 from registered PC
    o_PC_plus_4 <= std_logic_vector(unsigned(s_PC) + 4);

    -- Select next PC
    s_Next_PC <= i_Branch_Target_Addr when i_Take_Branch = '1'
                 else std_logic_vector(unsigned(s_PC) + 4);

    -- Synchronous register update
    process(i_CLK, i_RST)
    begin
        if i_RST = '1' then
            s_PC <= (others => '0');
        elsif rising_edge(i_CLK) then
            s_PC <= s_Next_PC;
        end if;
    end process;

    -- Output registered PC
    o_PC <= s_PC;

end rtl;
