library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_Fetch_Logic is
end entity tb_Fetch_Logic;

architecture behavioral of tb_Fetch_Logic is

    component Fetch_Logic is
        generic ( DATA_WIDTH : integer := 32 ); 
        port (
            i_CLK             : in  std_logic; 
            i_RST             : in  std_logic; 
            i_Jump            : in  std_logic; 
            i_Branch_Cond_Met : in  std_logic; 
            i_Target_Addr     : in  std_logic_vector(DATA_WIDTH-1 downto 0); 
            o_PC              : out std_logic_vector(DATA_WIDTH-1 downto 0); 
            o_PC_plus_4       : out std_logic_vector(DATA_WIDTH-1 downto 0) 
        );
    end component;

    constant CLK_PERIOD : time := 10 ns;


    signal s_CLK             : std_logic := '0';
    signal s_RST             : std_logic;
    signal s_Jump            : std_logic;
    signal s_Branch_Cond_Met : std_logic;
    signal s_Target_Addr     : std_logic_vector(31 downto 0);
    signal s_PC              : std_logic_vector(31 downto 0);
    signal s_PC_plus_4       : std_logic_vector(31 downto 0);

begin

    uut : Fetch_Logic
        port map (
            i_CLK             => s_CLK,
            i_RST             => s_RST,
            i_Jump            => s_Jump,
            i_Branch_Cond_Met => s_Branch_Cond_Met,
            i_Target_Addr     => s_Target_Addr,
            o_PC              => s_PC,
            o_PC_plus_4       => s_PC_plus_4
        );


    clk_process : process
    begin
        s_CLK <= '0';
        wait for CLK_PERIOD / 2;
        s_CLK <= '1';
        wait for CLK_PERIOD / 2;
    end process;
    

    stim_proc : process
    begin

        s_RST <= '1'; 
        s_Jump <= '0';
        s_Branch_Cond_Met <= '0';
        s_Target_Addr <= (others => '0');
        wait for CLK_PERIOD;



        s_RST <= '0';
        wait for CLK_PERIOD;


        wait for CLK_PERIOD;



        s_Branch_Cond_Met <= '1'; 
        s_Target_Addr     <= x"FFFF0000";
        s_Jump            <= '0';
        wait for CLK_PERIOD;
"


        s_Branch_Cond_Met <= '0';
        wait for CLK_PERIOD;

        s_Jump <= '1';
        s_Target_Addr <= x"12345678";
        wait for CLK_PERIOD;


        wait;
    end process;

end architecture behavioral;
