library IEEE;
use IEEE.std_logic_1164.all;

entity tb_MySecondRISCVDatapath is
end entity tb_MySecondRISCVDatapath;

architecture behavioral of tb_MySecondRISCVDatapath is

    component MySecondRISCVDatapath_updated is
        port (
            i_CLK           : in  std_logic;
            i_RST           : in  std_logic;
            i_RegWrite      : in  std_logic;
            i_ALUSrc        : in  std_logic;
            i_MemWrite      : in  std_logic;
            i_MemToReg      : in  std_logic;
            i_WritePCSel    : in  std_logic;
            i_ALU_Sel       : in  std_logic_vector(3 downto 0);
            i_PC            : in  std_logic_vector(31 downto 0);
            i_PC_plus_4     : in  std_logic_vector(31 downto 0);
            i_Instruction   : in  std_logic_vector(31 downto 0);
            i_DMem_ReadData : in  std_logic_vector(31 downto 0);
            i_ImmSel        : in  std_logic_vector(1 downto 0);
            i_ALU_A_Sel     : in  std_logic;
            i_WriteLUI      : in  std_logic;
            o_Zero          : out std_logic;
            o_ALUOut        : out std_logic_vector(31 downto 0);
            o_DMemAddr      : out std_logic_vector(31 downto 0);
            o_DMemData      : out std_logic_vector(31 downto 0);
            o_RegWrAddr     : out std_logic_vector(4 downto 0);
            o_RegWrData     : out std_logic_vector(31 downto 0)
        );
    end component; 
    

    signal s_CLK           : std_logic := '0';
    signal s_RST           : std_logic;
    signal s_RegWrite      : std_logic;
    signal s_ALUSrc        : std_logic;
    signal s_MemWrite      : std_logic;
    signal s_MemToReg      : std_logic;
    signal s_WritePCSel    : std_logic;
    signal s_ALU_Sel       : std_logic_vector(3 downto 0);
    signal s_PC            : std_logic_vector(31 downto 0);
    signal s_PC_plus_4     : std_logic_vector(31 downto 0);
    signal s_Instruction   : std_logic_vector(31 downto 0);
    signal s_DMem_ReadData : std_logic_vector(31 downto 0);
    signal s_ImmSel        : std_logic_vector(1 downto 0);
    signal s_ALU_A_Sel     : std_logic;
    signal s_WriteLUI      : std_logic;


    signal s_Zero          : std_logic;
    signal s_ALUOut        : std_logic_vector(31 downto 0);
    signal s_DMemAddr      : std_logic_vector(31 downto 0);
    signal s_DMemData      : std_logic_vector(31 downto 0);
    signal s_RegWrAddr     : std_logic_vector(4 downto 0);
    signal s_RegWrData     : std_logic_vector(31 downto 0);

    constant CLK_PERIOD : time := 10 ns;

begin


    uut : MySecondRISCVDatapath_updated port map (
        i_CLK           => s_CLK,
        i_RST           => s_RST,
        i_RegWrite      => s_RegWrite,
        i_ALUSrc        => s_ALUSrc,
        i_MemWrite      => s_MemWrite,
        i_MemToReg      => s_MemToReg,
        i_WritePCSel    => s_WritePCSel,
        i_ALU_Sel       => s_ALU_Sel,
        i_PC            => s_PC,
        i_PC_plus_4     => s_PC_plus_4,
        i_Instruction   => s_Instruction,
        i_DMem_ReadData => s_DMem_ReadData,
        i_ImmSel        => s_ImmSel,
        i_ALU_A_Sel     => s_ALU_A_Sel,
        i_WriteLUI      => s_WriteLUI,
        o_Zero          => s_Zero,
        o_ALUOut        => s_ALUOut,
        o_DMemAddr      => s_DMemAddr,
        o_DMemData      => s_DMemData,
        o_RegWrAddr     => s_RegWrAddr,
        o_RegWrData     => s_RegWrData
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
        s_RegWrite <= '0'; s_ALUSrc <= '0'; s_MemWrite <= '0'; s_MemToReg <= '0';
        s_WritePCSel <= '0'; s_ALU_A_Sel <= '0'; s_WriteLUI <= '0';
        s_ALU_Sel <= "0000"; s_PC <= (others => '0'); s_PC_plus_4 <= (others => '0');
        s_Instruction <= (others => '0'); s_DMem_ReadData <= (others => '0'); s_ImmSel <= "00";
        wait for CLK_PERIOD;
        s_RST <= '0';
        wait for CLK_PERIOD;

        -- ADDI x1, x0, 10  (0x00A00093)

        s_Instruction <= x"00A00093";
        s_RegWrite    <= '1';
        s_ALUSrc      <= '1';    
        s_MemToReg    <= '0';
        s_ALU_Sel     <= "0000"; 
        s_ImmSel      <= "00";   
        s_ALU_A_Sel   <= '0';    
        s_WriteLUI    <= '0';
        s_WritePCSel  <= '0';

        wait for CLK_PERIOD;
 

        --  ADDI x2, x0, 5   (0x00500113)

        s_Instruction <= x"00500113";

        wait for CLK_PERIOD;


        -- ADD x3, x1, x2  (0x002081B3)

        s_Instruction <= x"002081B3";
        s_RegWrite    <= '1';
        s_ALUSrc      <= '0';     
        s_MemToReg    <= '0';
        s_ALU_Sel     <= "0000"; 
        s_ALU_A_Sel   <= '0';     

        wait for CLK_PERIOD;

        

        s_Instruction <= (others => '0');
        s_RegWrite    <= '0';
        wait;
    end process;

end architecture behavioral;
