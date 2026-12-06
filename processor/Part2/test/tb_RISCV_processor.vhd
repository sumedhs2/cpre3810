library IEEE;
use IEEE.std_logic_1164.all;

entity tb_RISCV_processor is
end entity tb_RISCV_processor;

architecture behavioral of tb_RISCV_processor is

    component RISCV_processor is
        generic (N : integer := 32);
        port (
            iCLK            : in std_logic;
            iRST            : in std_logic;
            iInstLd         : in std_logic;
            iInstAddr       : in std_logic_vector(N-1 downto 0);
            iInstExt        : in std_logic_vector(N-1 downto 0);
            oALUOut         : out std_logic_vector(N-1 downto 0)
        );
    end component; 


    signal s_CLK     : std_logic := '0';
    signal s_RST     : std_logic;
    signal s_InstLd  : std_logic;
    signal s_InstAddr: std_logic_vector(31 downto 0);
    signal s_InstExt : std_logic_vector(31 downto 0);
    

    signal s_ALUOut  : std_logic_vector(31 downto 0);

    constant CLK_PERIOD : time := 10 ns;

begin

    uut : RISCV_processor
        port map (
            iCLK      => s_CLK,
            iRST      => s_RST,
            iInstLd   => s_InstLd,
            iInstAddr => s_InstAddr,
            iInstExt  => s_InstExt,
            oALUOut   => s_ALUOut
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

        s_RST     <= '1';
        s_InstLd  <= '0'; 
        s_InstAddr<= (others => '0');
        s_InstExt <= (others => '0');
        wait for CLK_PERIOD;
        
        s_RST <= '0';
        s_InstLd  <= '1'; 
        wait for CLK_PERIOD;

        
        -- addi x1, x0, 10  (0x00A00093)
        s_InstExt <= x"00A00093";
        wait for CLK_PERIOD;


        -- addi x2, x0, 5   (0x00500113)
        s_InstExt <= x"00500113";
        wait for CLK_PERIOD;

        --add x3, x1, x2  (0x002081B3)
        s_InstExt <= x"002081B3";
        wait for CLK_PERIOD;
        
        -- beq x0, x0, 8 (0x00000463)

        s_InstExt <= x"00000463";
        wait for CLK_PERIOD;
        
        --nop (0x00000013)
        s_InstExt <= x"00000013";
        wait for CLK_PERIOD;

        s_InstLd <= '0';
        wait;
    end process;

end architecture behavioral;
