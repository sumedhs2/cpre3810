library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_mem is
end entity tb_mem;

architecture behavioral of tb_mem is

    component mem is
        generic (
            DATA_WIDTH : natural := 32; 
            ADDR_WIDTH : natural := 10 
        );
        port (
            clk  : in  std_logic; 
            addr : in  std_logic_vector((ADDR_WIDTH-1) downto 0); 
            data : in  std_logic_vector((DATA_WIDTH-1) downto 0); 
            we   : in  std_logic; 
            q    : out std_logic_vector((DATA_WIDTH-1) downto 0) 
        );
    end component;

    constant CLK_PERIOD : time := 10 ns;
    constant ADDR_WIDTH : natural := 10;
    constant DATA_WIDTH : natural := 32;


    signal s_clk  : std_logic := '0';
    signal s_addr : std_logic_vector((ADDR_WIDTH-1) downto 0);
    signal s_data : std_logic_vector((DATA_WIDTH-1) downto 0);
    signal s_we   : std_logic;
    signal s_q    : std_logic_vector((DATA_WIDTH-1) downto 0);

begin

    uut : mem
        generic map (
            DATA_WIDTH => DATA_WIDTH,
            ADDR_WIDTH => ADDR_WIDTH
        )
        port map (
            clk  => s_clk,
            addr => s_addr,
            data => s_data,
            we   => s_we,
            q    => s_q
        );


    clk_process : process
    begin
        s_clk <= '0';
        wait for CLK_PERIOD / 2;
        s_clk <= '1';
        wait for CLK_PERIOD / 2;
    end process;


    stim_proc : process
    begin

        s_we   <= '1';
        s_addr <= std_logic_vector(to_unsigned(5, ADDR_WIDTH));
        s_data <= x"DEADBEEF";
        wait for CLK_PERIOD; 

        
        s_addr <= std_logic_vector(to_unsigned(10, ADDR_WIDTH));
        s_data <= x"CAFEF00D";
        wait for CLK_PERIOD;

        s_we   <= '0';
        s_addr <= std_logic_vector(to_unsigned(5, ADDR_WIDTH));
        wait for CLK_PERIOD / 4; 



        s_addr <= std_logic_vector(to_unsigned(10, ADDR_WIDTH));
        wait for CLK_PERIOD; 

        

        s_addr <= std_logic_vector(to_unsigned(1, ADDR_WIDTH));
        wait for CLK_PERIOD; 


        wait;
    end process;

end architecture behavioral;
