library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Fetch_Logic is
    generic ( DATA_WIDTH : integer := 32 );
    port ( 
        i_CLK, i_RST : in std_logic;
        i_Stall      : in std_logic;
        i_Jump       : in std_logic; 
        i_Branch_Cond_Met : in std_logic;
        i_Target_Addr : in std_logic_vector(DATA_WIDTH-1 downto 0);
        o_PC          : out std_logic_vector(DATA_WIDTH-1 downto 0);
        o_PC_plus_4   : out std_logic_vector(DATA_WIDTH-1 downto 0)
    );
end Fetch_Logic;

architecture rtl of Fetch_Logic is
    signal s_PC, s_Next_PC : std_logic_vector(DATA_WIDTH-1 downto 0);
    signal s_PC_Plus_4_Internal : std_logic_vector(DATA_WIDTH-1 downto 0);
begin
    s_PC_Plus_4_Internal <= std_logic_vector(unsigned(s_PC) + 4);

    s_Next_PC <= i_Target_Addr when i_Jump = '1' else             
                 i_Target_Addr when i_Branch_Cond_Met = '1' else  
                 s_PC_Plus_4_Internal;

    process(i_CLK, i_RST)
    begin
        if i_RST = '1' then
            s_PC <= x"00400000";
        elsif rising_edge(i_CLK) then
            if i_Stall = '0' then  -- Only update if NOT Stalled
                s_PC <= s_Next_PC;
            end if;
        end if;
    end process;

    o_PC <= s_PC;
    o_PC_plus_4 <= s_PC_Plus_4_Internal;
end rtl;