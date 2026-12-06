library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MySecondRISCVDatapath_updated is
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
        

        i_ImmSel        : in  std_logic_vector(1 downto 0); -- 00=I, 
        i_ALU_A_Sel     : in  std_logic; -- 0=ReadData1, 1=PC
        i_WriteLUI      : in  std_logic; -- 1=Select U-Imm for WriteBack

        o_Zero          : out std_logic;
o_ALUOut        : out std_logic_vector(31 downto 0);

o_DMemAddr      : out std_logic_vector(31 downto 0);

o_DMemData      : out std_logic_vector(31 downto 0);

o_RegWrAddr     : out std_logic_vector(4 downto 0);
o_RegWrData     : out std_logic_vector(31 downto 0)
    );
end MySecondRISCVDatapath_updated;

architecture structural of MySecondRISCVDatapath_updated is


    component register_file is
        port( i_CLK       : in  std_logic; i_RST       : in  std_logic; i_RegWrite  : in  std_logic;
              i_rs1_addr  : in  std_logic_vector(4 downto 0); i_rs2_addr  : in  std_logic_vector(4 downto 0);
              i_rd_addr   : in  std_logic_vector(4 downto 0); i_WriteData : in  std_logic_vector(31 downto 0);
              o_ReadData1 : out std_logic_vector(31 downto 0); o_ReadData2 : out std_logic_vector(31 downto 0) );
    end component;
    component riscv_alu is
        generic (N : integer := 32);
        port ( i_A      : in  std_logic_vector(N-1 downto 0); i_B      : in  std_logic_vector(N-1 downto 0);
               i_ALU_Sel: in  std_logic_vector(3 downto 0); o_F      : out std_logic_vector(N-1 downto 0);
               o_Zero   : out std_logic );
    end component;
    component extender_12_to_32 is
        port ( data_in  : in  std_logic_vector(11 downto 0); sign_ext : in  std_logic;
               data_out : out std_logic_vector(31 downto 0) );
    end component;
    component my_mux2t1_N is
        generic(N : integer := 32);
        port( i_S  : in  std_logic; i_D0 : in  std_logic_vector(N-1 downto 0); i_D1 : in  std_logic_vector(N-1 downto 0);
              o_O  : out std_logic_vector(N-1 downto 0) );
    end component;
    

    signal s_ReadData1     : std_logic_vector(31 downto 0);
    signal s_ReadData2     : std_logic_vector(31 downto 0);
    signal s_Extended_Imm_I: std_logic_vector(31 downto 0);
    signal s_Extended_Imm_U: std_logic_vector(31 downto 0);
    signal s_Extended_Imm_S: std_logic_vector(31 downto 0);
    signal s_Imm_Mux_Out   : std_logic_vector(31 downto 0);
    signal s_ALU_A         : std_logic_vector(31 downto 0);
    signal s_ALU_B         : std_logic_vector(31 downto 0);
    signal s_ALU_Result    : std_logic_vector(31 downto 0);
    signal s_Write_Back_Data_Mux1 : std_logic_vector(31 downto 0);
    signal s_Write_Back_Data_Mux2 : std_logic_vector(31 downto 0);
    signal s_Write_Back_Data_Final: std_logic_vector(31 downto 0);


    signal s_Load_Processed_Data : std_logic_vector(31 downto 0);


    constant F3_LB  : std_logic_vector(2 downto 0) := "000";
    constant F3_LH  : std_logic_vector(2 downto 0) := "001";
    constant F3_LW  : std_logic_vector(2 downto 0) := "010";
    constant F3_LBU : std_logic_vector(2 downto 0) := "100";
    constant F3_LHU : std_logic_vector(2 downto 0) := "101";

begin

    RegFile_inst : register_file port map (
        i_CLK => i_CLK, i_RST => i_RST, i_RegWrite => i_RegWrite,
        i_rs1_addr => i_Instruction(19 downto 15), i_rs2_addr => i_Instruction(24 downto 20),
        i_rd_addr => i_Instruction(11 downto 7), i_WriteData => s_Write_Back_Data_Final,
        o_ReadData1 => s_ReadData1, o_ReadData2 => s_ReadData2 );


    Extender_inst : extender_12_to_32 port map (
        data_in => i_Instruction(31 downto 20), sign_ext => '1', data_out => s_Extended_Imm_I );


    s_Extended_Imm_U <= i_Instruction(31 downto 12) & x"000";


    s_Extended_Imm_S <= std_logic_vector(resize(signed(i_Instruction(31 downto 25) & i_Instruction(11 downto 7)), 32));


    with i_ImmSel select s_Imm_Mux_Out <=
        s_Extended_Imm_I when "00",  -- I-type
        s_Extended_Imm_U when "01",  -- U-type
        s_Extended_Imm_S when "10",  -- S-type
        (others => '0')  when others;

    ALUSrcMux_inst : my_mux2t1_N port map (
        i_S => i_ALUSrc, i_D0 => s_ReadData2, i_D1 => s_Imm_Mux_Out, o_O => s_ALU_B );


    ALU_A_Mux_inst : my_mux2t1_N port map (
        i_S => i_ALU_A_Sel, i_D0 => s_ReadData1, i_D1 => i_PC, o_O => s_ALU_A );


    ALU_inst : riscv_alu port map (
        i_A => s_ALU_A, i_B => s_ALU_B, i_ALU_Sel => i_ALU_Sel,
        o_F => s_ALU_Result, o_Zero => o_Zero );


    LOAD_PROCESSOR : process(i_DMem_ReadData, s_ALU_Result, i_Instruction, i_MemToReg) 
        variable byte     : std_logic_vector(7 downto 0);
        variable halfword : std_logic_vector(15 downto 0);
    begin

        s_Load_Processed_Data <= i_DMem_ReadData;


        case s_ALU_Result(1 downto 0) is
            when "00" => 
                byte := i_DMem_ReadData(7 downto 0);
                halfword := i_DMem_ReadData(15 downto 0);
            when "01" =>
                byte := i_DMem_ReadData(15 downto 8);
                halfword := (others => 'X'); 
            when "10" => 
                byte := i_DMem_ReadData(23 downto 16);
                halfword := i_DMem_ReadData(31 downto 16);
            when "11" => 
                byte := i_DMem_ReadData(31 downto 24);
                halfword := (others => 'X'); 
            when others =>
                byte := (others => 'X');
                halfword := (others => 'X');
        end case;

        
        if i_MemToReg = '1' then
            case i_Instruction(14 downto 12) is -- funct3
                when F3_LB => 
                    s_Load_Processed_Data <= std_logic_vector(resize(signed(byte), 32));
                when F3_LH => 
                    s_Load_Processed_Data <= std_logic_vector(resize(signed(halfword), 32));
                when F3_LBU => 
                    s_Load_Processed_Data <= std_logic_vector(resize(unsigned(byte), 32));
                when F3_LHU => 
                    s_Load_Processed_Data <= std_logic_vector(resize(unsigned(halfword), 32));
                when F3_LW => 
                    s_Load_Processed_Data <= i_DMem_ReadData; 
                when others =>
                    s_Load_Processed_Data <= i_DMem_ReadData;
            end case;
        end if;
    end process LOAD_PROCESSOR;



    WriteBackMux1_inst : my_mux2t1_N port map (
        i_S => i_MemToReg,
        i_D0 => s_ALU_Result,         
        i_D1 => s_Load_Processed_Data, 
        o_O => s_Write_Back_Data_Mux1 );


    WriteBackMux_JAL_inst : my_mux2t1_N port map (
        i_S => i_WritePCSel, i_D0 => s_Write_Back_Data_Mux1, i_D1 => i_PC_plus_4,
        o_O => s_Write_Back_Data_Mux2 );


    WriteBackMux_LUI_inst : my_mux2t1_N port map (
        i_S => i_WriteLUI, i_D0 => s_Write_Back_Data_Mux2, i_D1 => s_Extended_Imm_U,
        o_O => s_Write_Back_Data_Final );

    o_ALUOut    <= (others => '0') when i_RST = '1' else s_ALU_Result;
    o_DMemAddr  <= (others => '0') when i_RST = '1' else s_ALU_Result;
    o_DMemData  <= (others => '0') when i_RST = '1' else s_ReadData2;
    o_RegWrAddr <= (others => '0') when i_RST = '1' else i_Instruction(11 downto 7);
    o_RegWrData <= (others => '0') when i_RST = '1' else s_Write_Back_Data_Final;
end structural;
