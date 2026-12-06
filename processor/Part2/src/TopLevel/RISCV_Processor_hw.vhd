library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity RISCV_processor_hw is
    generic (N : integer := 32);
    port (
        iCLK            : in std_logic;
        iRST            : in std_logic;
        iInstLd         : in std_logic;
        iInstAddr       : in std_logic_vector(N-1 downto 0);
        iInstExt        : in std_logic_vector(N-1 downto 0);
        oALUOut         : out std_logic_vector(N-1 downto 0)
    );
end RISCV_processor_hw;

architecture structural of RISCV_processor_hw is

    component Fetch_Logic is
        generic ( DATA_WIDTH : integer := 32 );
        port ( i_CLK : in std_logic; i_RST : in std_logic;
            i_Stall : in std_logic; 
            i_Jump : in std_logic; i_Branch_Cond_Met : in std_logic;
            i_Target_Addr : in std_logic_vector(DATA_WIDTH-1 downto 0);
            o_PC : out std_logic_vector(DATA_WIDTH-1 downto 0);
            o_PC_plus_4 : out std_logic_vector(DATA_WIDTH-1 downto 0));
    end component;

    component mem is
        generic ( DATA_WIDTH : natural := 32; ADDR_WIDTH : natural := 10 );
        port ( clk : in std_logic; addr : in std_logic_vector(ADDR_WIDTH-1 downto 0);
            data : in std_logic_vector(DATA_WIDTH-1 downto 0); we : in std_logic;
            q : out std_logic_vector(DATA_WIDTH-1 downto 0));
    end component;

    component Control_Logic is
        port ( i_Opcode : in std_logic_vector(6 downto 0); i_Funct3 : in std_logic_vector(2 downto 0);
            i_Funct7 : in std_logic_vector(6 downto 0); i_Inst_31_20 : in std_logic_vector(11 downto 0);
            o_RegWrite : out std_logic; o_ALUSrc : out std_logic; o_MemWrite : out std_logic;
            o_MemToReg : out std_logic; o_Branch : out std_logic; o_Jump : out std_logic;
            o_ALU_Control : out std_logic_vector(3 downto 0); o_Halt : out std_logic;
            o_WritePCSel : out std_logic; o_ImmSel : out std_logic_vector(1 downto 0);
            o_ALU_A_Sel : out std_logic; o_WriteLUI : out std_logic);
    end component;

    component register_file is
        port( i_CLK : in std_logic; i_RST : in std_logic; i_RegWrite : in std_logic;
              i_rs1_addr : in std_logic_vector(4 downto 0); i_rs2_addr : in std_logic_vector(4 downto 0);
              i_rd_addr : in std_logic_vector(4 downto 0); i_WriteData : in std_logic_vector(31 downto 0);
              o_ReadData1 : out std_logic_vector(31 downto 0); o_ReadData2 : out std_logic_vector(31 downto 0) );
    end component;

    component extender_12_to_32 is
        port ( data_in : in std_logic_vector(11 downto 0); sign_ext : in std_logic;
               data_out : out std_logic_vector(31 downto 0) );
    end component;

    component riscv_alu is
        generic (N : integer := 32);
        port ( i_A : in std_logic_vector(N-1 downto 0); i_B : in std_logic_vector(N-1 downto 0);
               i_ALU_Sel : in std_logic_vector(3 downto 0); o_F : out std_logic_vector(N-1 downto 0);
               o_Zero : out std_logic );
    end component;

    component my_mux2t1_N is
        generic(N : integer := 32);
        port( i_S : in std_logic; i_D0 : in std_logic_vector(N-1 downto 0); i_D1 : in std_logic_vector(N-1 downto 0);
              o_O : out std_logic_vector(N-1 downto 0) );
    end component;

    component reg_IF_ID is
        port (i_CLK, i_RST : in std_logic;
              i_Flush, i_Stall : in std_logic; 
              i_PC, i_PC4, i_Inst : in std_logic_vector(31 downto 0);
              o_PC, o_PC4, o_Inst : out std_logic_vector(31 downto 0));
    end component;

    component reg_ID_EX is
        port (i_CLK, i_RST : in std_logic;
              i_RegWrite, i_MemToReg, i_MemWrite, i_ALUSrc, i_ALUASel, i_WritePCSel, i_WriteLUI, i_Halt : in std_logic;
              i_ALUControl : in std_logic_vector(3 downto 0);
              i_PC, i_PC4, i_RD1, i_RD2, i_Imm : in std_logic_vector(31 downto 0);
              i_RdAddr : in std_logic_vector(4 downto 0);
              i_Rs1Addr, i_Rs2Addr : in std_logic_vector(4 downto 0);
              o_RegWrite, o_MemToReg, o_MemWrite, o_ALUSrc, o_ALUASel, o_WritePCSel, o_WriteLUI, o_Halt : out std_logic;
              o_ALUControl : out std_logic_vector(3 downto 0);
              o_PC, o_PC4, o_RD1, o_RD2, o_Imm : out std_logic_vector(31 downto 0);
              o_RdAddr : out std_logic_vector(4 downto 0);
              o_Rs1Addr, o_Rs2Addr : out std_logic_vector(4 downto 0));
    end component;

    component reg_EX_MEM is
        port (i_CLK, i_RST : in std_logic;
              i_RegWrite, i_MemToReg, i_MemWrite, i_WritePCSel, i_WriteLUI, i_Halt : in std_logic;
              i_PC4, i_ALUResult, i_WriteData : in std_logic_vector(31 downto 0);
              i_RdAddr : in std_logic_vector(4 downto 0);
              o_RegWrite, o_MemToReg, o_MemWrite, o_WritePCSel, o_WriteLUI, o_Halt : out std_logic;
              o_PC4, o_ALUResult, o_WriteData : out std_logic_vector(31 downto 0);
              o_RdAddr : out std_logic_vector(4 downto 0));
    end component;

    component reg_MEM_WB is
        port (i_CLK, i_RST : in std_logic;
              i_RegWrite, i_MemToReg, i_WritePCSel, i_WriteLUI, i_Halt : in std_logic;
              i_PC4, i_MemData, i_ALUResult : in std_logic_vector(31 downto 0);
              i_RdAddr : in std_logic_vector(4 downto 0);
              o_RegWrite, o_MemToReg, o_WritePCSel, o_WriteLUI, o_Halt : out std_logic;
              o_PC4, o_MemData, o_ALUResult : out std_logic_vector(31 downto 0);
              o_RdAddr : out std_logic_vector(4 downto 0));
    end component;

    signal s_IF_PC, s_IF_PC4, s_IF_Inst, s_IF_MuxedInst : std_logic_vector(31 downto 0);
    signal s_IMemAddr : std_logic_vector(31 downto 0);

    signal s_ID_PC, s_ID_PC4, s_ID_Inst : std_logic_vector(31 downto 0);
    signal s_Flush, s_Stall : std_logic; 

    signal s_ID_RegWrite, s_ID_MemToReg, s_ID_MemWrite, s_ID_ALUSrc, s_ID_Branch, s_ID_Jump, s_ID_Halt, s_ID_WritePCSel, s_ID_ALUASel, s_ID_WriteLUI : std_logic;
    signal s_ID_ALUControl : std_logic_vector(3 downto 0);
    signal s_ID_ImmSel : std_logic_vector(1 downto 0);
    signal s_ID_RD1, s_ID_RD2 : std_logic_vector(31 downto 0);
    signal s_ID_RD1_Final, s_ID_RD2_Final : std_logic_vector(31 downto 0);
    signal s_ID_ExtImm_I, s_ID_ExtImm_S, s_ID_ExtImm_U, s_ID_Imm : std_logic_vector(31 downto 0);

    signal s_ID_RegWrite_In, s_ID_MemToReg_In, s_ID_MemWrite_In, s_ID_ALUSrc_In, s_ID_WritePCSel_In, s_ID_WriteLUI_In, s_ID_Halt_In : std_logic;
    signal s_ID_ALUASel_In : std_logic;
    signal s_ID_ALUControl_In : std_logic_vector(3 downto 0);

    signal s_Branch_Met : std_logic;
    signal s_Jump_Target, s_Branch_Target, s_Final_Target : std_logic_vector(31 downto 0);
    signal s_ID_RD1_Signed, s_ID_RD2_Signed : signed(31 downto 0);
    signal s_ID_RD1_Unsigned, s_ID_RD2_Unsigned : unsigned(31 downto 0);

    signal s_EX_RegWrite, s_EX_MemToReg, s_EX_MemWrite, s_EX_ALUSrc, s_EX_ALUASel, s_EX_WritePCSel, s_EX_WriteLUI, s_EX_Halt : std_logic;
    signal s_EX_ALUControl : std_logic_vector(3 downto 0);
    signal s_EX_PC, s_EX_PC4, s_EX_RD1, s_EX_RD2, s_EX_Imm : std_logic_vector(31 downto 0);
    signal s_EX_RdAddr, s_EX_Rs1Addr, s_EX_Rs2Addr : std_logic_vector(4 downto 0);

    signal s_ForwardA, s_ForwardB : std_logic_vector(1 downto 0);
    signal s_Forwarded_A, s_Forwarded_B : std_logic_vector(31 downto 0);

    signal s_EX_ALU_A, s_EX_ALU_B, s_EX_ALUResult : std_logic_vector(31 downto 0);
    signal s_EX_Result_Final : std_logic_vector(31 downto 0); 
    signal s_EX_Zero : std_logic;

    signal s_MEM_RegWrite, s_MEM_MemToReg, s_MEM_MemWrite, s_MEM_WritePCSel, s_MEM_WriteLUI, s_MEM_Halt : std_logic;
    signal s_MEM_PC4, s_MEM_ALUResult, s_MEM_WriteData : std_logic_vector(31 downto 0);
    signal s_MEM_RdAddr : std_logic_vector(4 downto 0);

    signal s_MEM_ReadData : std_logic_vector(31 downto 0);

    signal s_WB_RegWrite, s_WB_MemToReg, s_WB_WritePCSel, s_WB_WriteLUI, s_WB_Halt : std_logic;
    signal s_WB_PC4, s_WB_MemData, s_WB_ALUResult : std_logic_vector(31 downto 0);
    signal s_WB_RdAddr : std_logic_vector(4 downto 0);

    signal s_WB_Data_Mux1, s_WB_Data_Mux2, s_WB_FinalData : std_logic_vector(31 downto 0);

    signal s_DMemWr    : std_logic;
    signal s_DMemAddr  : std_logic_vector(31 downto 0);
    signal s_DMemData  : std_logic_vector(31 downto 0);
    signal s_RegWr     : std_logic;
    signal s_RegWrAddr : std_logic_vector(4 downto 0);
    signal s_RegWrData : std_logic_vector(31 downto 0);
    signal s_Halt      : std_logic;
    signal s_Ovfl      : std_logic;

begin

    s_DMemWr    <= s_MEM_MemWrite;
    s_DMemAddr  <= s_MEM_ALUResult;
    s_DMemData  <= s_MEM_WriteData;
    s_RegWr     <= s_WB_RegWrite;
    s_RegWrAddr <= s_WB_RdAddr;
    s_RegWrData <= s_WB_FinalData;
    s_Halt      <= s_WB_Halt;
    s_Ovfl      <= '0'; 

    process(s_ID_Inst, s_ID_Branch, s_ID_Jump,
            s_EX_RegWrite, s_EX_RdAddr, s_EX_MemToReg,
            s_MEM_RegWrite, s_MEM_RdAddr)
    begin
        s_Stall <= '0';

        if (s_EX_MemToReg = '1' and s_EX_RdAddr /= "00000") then
            if (s_EX_RdAddr = s_ID_Inst(19 downto 15)) or (s_EX_RdAddr = s_ID_Inst(24 downto 20)) then
                s_Stall <= '1';
            end if;
        end if;

        if (s_ID_Branch = '1') then
             if (s_ID_Inst(19 downto 15) /= "00000") and 
                ((s_EX_RegWrite = '1' and s_EX_RdAddr = s_ID_Inst(19 downto 15)) or 
                 (s_MEM_RegWrite = '1' and s_MEM_RdAddr = s_ID_Inst(19 downto 15))) then
                 s_Stall <= '1';
             end if;
             if (s_ID_Inst(24 downto 20) /= "00000") and 
                ((s_EX_RegWrite = '1' and s_EX_RdAddr = s_ID_Inst(24 downto 20)) or 
                 (s_MEM_RegWrite = '1' and s_MEM_RdAddr = s_ID_Inst(24 downto 20))) then
                 s_Stall <= '1';
             end if;

        elsif (s_ID_Jump = '1' and s_ID_Inst(6 downto 0) = "1100111") then 
             if (s_ID_Inst(19 downto 15) /= "00000") and 
                ((s_EX_RegWrite = '1' and s_EX_RdAddr = s_ID_Inst(19 downto 15)) or 
                 (s_MEM_RegWrite = '1' and s_MEM_RdAddr = s_ID_Inst(19 downto 15))) then
                 s_Stall <= '1';
             end if;
        end if;
    end process;

    with iInstLd select
        s_IMemAddr <= s_IF_PC when '0',
                      iInstAddr when others;

    IMem: mem
        generic map(DATA_WIDTH => 32, ADDR_WIDTH => 10)
        port map(clk => iCLK, 
				addr => s_IMemAddr(11 downto 2),
				data => iInstExt,
				we => iInstLd, 
				q => s_IF_Inst);

    s_IF_MuxedInst <= iInstExt when iInstLd = '1' else s_IF_Inst;

    Fetch_inst: Fetch_Logic
        port map(i_CLK => iCLK, 
				 i_RST => iRST, 
                 i_Stall => s_Stall, -- Freeze PC
                 i_Jump => s_ID_Jump, 
				 i_Branch_Cond_Met => s_Branch_Met,
                 i_Target_Addr => s_Final_Target,
				 o_PC => s_IF_PC, 
				 o_PC_plus_4 => s_IF_PC4);

  s_Flush <= (s_ID_Jump or s_Branch_Met) and (not s_Stall);

    REG_IF_ID_inst: reg_IF_ID
        port map(i_CLK => iCLK, i_RST => iRST, 
                 i_Flush => s_Flush, 
                 i_Stall => s_Stall, -- Freeze IF/ID
                 i_PC => s_IF_PC, 
				 i_PC4 => s_IF_PC4,
				 i_Inst => s_IF_MuxedInst,
                 o_PC => s_ID_PC,
				 o_PC4 => s_ID_PC4,
				 o_Inst => s_ID_Inst);

    Control_inst: Control_Logic
        port map(i_Opcode => s_ID_Inst(6 downto 0), 
				 i_Funct3 => s_ID_Inst(14 downto 12), 
				 i_Funct7 => s_ID_Inst(31 downto 25),
                 i_Inst_31_20 => s_ID_Inst(31 downto 20),
                 o_RegWrite => s_ID_RegWrite,
				 o_ALUSrc => s_ID_ALUSrc,
				 o_MemWrite => s_ID_MemWrite,
				 o_MemToReg => s_ID_MemToReg,
                 o_Branch => s_ID_Branch,
				 o_Jump => s_ID_Jump,
				 o_ALU_Control => s_ID_ALUControl,
				 o_Halt => s_ID_Halt,
                 o_WritePCSel => s_ID_WritePCSel,
				 o_ImmSel => s_ID_ImmSel,
				 o_ALU_A_Sel => s_ID_ALUASel,
				 o_WriteLUI => s_ID_WriteLUI);

    RegFile_inst: register_file
        port map(i_CLK => iCLK,
				 i_RST => iRST,
				 i_RegWrite => s_WB_RegWrite,
                 i_rs1_addr => s_ID_Inst(19 downto 15),
				 i_rs2_addr => s_ID_Inst(24 downto 20),
				 i_rd_addr => s_WB_RdAddr,
                 i_WriteData => s_WB_FinalData, 
				 o_ReadData1 => s_ID_RD1, 
				 o_ReadData2 => s_ID_RD2);

    Extender_inst: extender_12_to_32
        port map(data_in => s_ID_Inst(31 downto 20),
				 sign_ext => '1', 
				 data_out => s_ID_ExtImm_I);
    
    s_ID_ExtImm_U <= s_ID_Inst(31 downto 12) & x"000";
    s_ID_ExtImm_S <= std_logic_vector(resize(signed(s_ID_Inst(31 downto 25) & s_ID_Inst(11 downto 7)), 32));

    with s_ID_ImmSel select
        s_ID_Imm <= s_ID_ExtImm_I when "00",
                    s_ID_ExtImm_U when "01",
                    s_ID_ExtImm_S when "10",
                    (others => '0') when others;

    s_ID_RD1_Final <= s_WB_FinalData when (s_WB_RegWrite = '1' and s_WB_RdAddr /= "00000" and s_WB_RdAddr = s_ID_Inst(19 downto 15)) else s_ID_RD1;
    s_ID_RD2_Final <= s_WB_FinalData when (s_WB_RegWrite = '1' and s_WB_RdAddr /= "00000" and s_WB_RdAddr = s_ID_Inst(24 downto 20)) else s_ID_RD2;

    s_ID_RD1_Signed <= signed(s_ID_RD1_Final); s_ID_RD2_Signed <= signed(s_ID_RD2_Final);
    s_ID_RD1_Unsigned <= unsigned(s_ID_RD1_Final); s_ID_RD2_Unsigned <= unsigned(s_ID_RD2_Final);
    
    s_Branch_Target <= std_logic_vector(signed(s_ID_PC) + signed(s_ID_Inst(31) & s_ID_Inst(7) & s_ID_Inst(30 downto 25) & s_ID_Inst(11 downto 8) & '0'));
    s_Jump_Target <= std_logic_vector(signed(s_ID_PC) + signed(s_ID_Inst(31) & s_ID_Inst(19 downto 12) & s_ID_Inst(20) & s_ID_Inst(30 downto 21) & '0'));

    process(s_ID_Branch, s_ID_Inst, s_ID_RD1_Signed, s_ID_RD2_Signed, s_ID_RD1_Unsigned, s_ID_RD2_Unsigned)
    begin
        s_Branch_Met <= '0';
        if s_ID_Branch = '1' then
            case s_ID_Inst(14 downto 12) is
                when "000" => if s_ID_RD1_Signed = s_ID_RD2_Signed then s_Branch_Met <= '1'; end if;
                when "001" => if s_ID_RD1_Signed /= s_ID_RD2_Signed then s_Branch_Met <= '1'; end if;
                when "100" => if s_ID_RD1_Signed < s_ID_RD2_Signed then s_Branch_Met <= '1'; end if;
                when "101" => if s_ID_RD1_Signed >= s_ID_RD2_Signed then s_Branch_Met <= '1'; end if;
                when "110" => if s_ID_RD1_Unsigned < s_ID_RD2_Unsigned then s_Branch_Met <= '1'; end if;
                when "111" => if s_ID_RD1_Unsigned >= s_ID_RD2_Unsigned then s_Branch_Met <= '1'; end if;
                when others => s_Branch_Met <= '0';
            end case;
        end if;
    end process;

    s_Final_Target <= std_logic_vector(signed(s_ID_RD1_Final) + signed(s_ID_ExtImm_I)) when (s_ID_Jump = '1' and s_ID_Inst(6 downto 0) = "1100111") else
                      s_Jump_Target when s_ID_Jump = '1' else s_Branch_Target;

    s_ID_RegWrite_In <= '0' when s_Stall = '1' else s_ID_RegWrite;
    s_ID_MemToReg_In <= '0' when s_Stall = '1' else s_ID_MemToReg;
    s_ID_MemWrite_In <= '0' when s_Stall = '1' else s_ID_MemWrite;
    s_ID_ALUSrc_In   <= '0' when s_Stall = '1' else s_ID_ALUSrc;
    s_ID_ALUASel_In  <= '0' when s_Stall = '1' else s_ID_ALUASel;
    s_ID_WritePCSel_In <= '0' when s_Stall = '1' else s_ID_WritePCSel;
    s_ID_WriteLUI_In <= '0' when s_Stall = '1' else s_ID_WriteLUI;
    s_ID_Halt_In     <= '0' when s_Stall = '1' else s_ID_Halt;
    s_ID_ALUControl_In <= (others=>'0') when s_Stall = '1' else s_ID_ALUControl;

    REG_ID_EX_inst: reg_ID_EX
        port map(i_CLK => iCLK,
				 i_RST => iRST,
                 i_RegWrite => s_ID_RegWrite_In, 
				 i_MemToReg => s_ID_MemToReg_In, 
				 i_MemWrite => s_ID_MemWrite_In,
                 i_ALUSrc => s_ID_ALUSrc_In, 
				 i_ALUASel => s_ID_ALUASel_In, 
				 i_WritePCSel => s_ID_WritePCSel_In,
                 i_WriteLUI => s_ID_WriteLUI_In,
				 i_Halt => s_ID_Halt_In, 
				 i_ALUControl => s_ID_ALUControl_In,
                 i_PC => s_ID_PC, 
				 i_PC4 => s_ID_PC4, 
                 i_RD1 => s_ID_RD1_Final, 
                 i_RD2 => s_ID_RD2_Final, 
                 i_Imm => s_ID_Imm,
                 i_RdAddr => s_ID_Inst(11 downto 7),
                 i_Rs1Addr => s_ID_Inst(19 downto 15), 
				 i_Rs2Addr => s_ID_Inst(24 downto 20),
                 o_RegWrite => s_EX_RegWrite, 
				 o_MemToReg => s_EX_MemToReg, o_MemWrite => s_EX_MemWrite,
                 o_ALUSrc => s_EX_ALUSrc, o_ALUASel => s_EX_ALUASel, o_WritePCSel => s_EX_WritePCSel,
                 o_WriteLUI => s_EX_WriteLUI, o_Halt => s_EX_Halt, o_ALUControl => s_EX_ALUControl,
                 o_PC => s_EX_PC, o_PC4 => s_EX_PC4, o_RD1 => s_EX_RD1, o_RD2 => s_EX_RD2, o_Imm => s_EX_Imm,
                 o_RdAddr => s_EX_RdAddr,
                 o_Rs1Addr => s_EX_Rs1Addr, o_Rs2Addr => s_EX_Rs2Addr);

    process(s_EX_Rs1Addr, s_EX_Rs2Addr, s_MEM_RdAddr, s_MEM_RegWrite, s_WB_RdAddr, s_WB_RegWrite)
    begin
        s_ForwardA <= "00";
        s_ForwardB <= "00";
        if (s_MEM_RegWrite = '1' and s_MEM_RdAddr /= "00000" and s_MEM_RdAddr = s_EX_Rs1Addr) then
            s_ForwardA <= "10";
        elsif (s_WB_RegWrite = '1' and s_WB_RdAddr /= "00000" and s_WB_RdAddr = s_EX_Rs1Addr) then
            s_ForwardA <= "01";
        end if;

        if (s_MEM_RegWrite = '1' and s_MEM_RdAddr /= "00000" and s_MEM_RdAddr = s_EX_Rs2Addr) then
            s_ForwardB <= "10";
        elsif (s_WB_RegWrite = '1' and s_WB_RdAddr /= "00000" and s_WB_RdAddr = s_EX_Rs2Addr) then
            s_ForwardB <= "01";
        end if;
    end process;

    with s_ForwardA select
        s_Forwarded_A <= s_EX_RD1 when "00",
                         s_WB_FinalData when "01", 
                         s_MEM_ALUResult when "10", 
                         s_EX_RD1 when others;

    with s_ForwardB select
        s_Forwarded_B <= s_EX_RD2 when "00",
                         s_WB_FinalData when "01",
                         s_MEM_ALUResult when "10",
                         s_EX_RD2 when others;

    ALU_A_Mux: my_mux2t1_N port map(i_S => s_EX_ALUASel,
									i_D0 => s_Forwarded_A, 
									i_D1 => s_EX_PC,
									o_O => s_EX_ALU_A);
    ALU_B_Mux: my_mux2t1_N port map(i_S => s_EX_ALUSrc, 
									i_D0 => s_Forwarded_B, 
									i_D1 => s_EX_Imm,
									o_O => s_EX_ALU_B);
    
    ALU_inst: riscv_alu
        port map(i_A => s_EX_ALU_A,
				i_B => s_EX_ALU_B, 
				i_ALU_Sel => s_EX_ALUControl,
				o_F => s_EX_ALUResult, 
				o_Zero => s_EX_Zero);

    s_EX_Result_Final <= s_EX_Imm when s_EX_WriteLUI = '1' else s_EX_ALUResult;

    REG_EX_MEM_inst: reg_EX_MEM
        port map(i_CLK => iCLK, i_RST => iRST,
                 i_RegWrite => s_EX_RegWrite, 
				 i_MemToReg => s_EX_MemToReg,
				 i_MemWrite => s_EX_MemWrite,
                 i_WritePCSel => s_EX_WritePCSel, 
				 i_WriteLUI => s_EX_WriteLUI, 
				 i_Halt => s_EX_Halt,
                 i_PC4 => s_EX_PC4, 
                 i_ALUResult => s_EX_Result_Final, 
                 i_WriteData => s_Forwarded_B, 
                 i_RdAddr => s_EX_RdAddr,
                 o_RegWrite => s_MEM_RegWrite,
				 o_MemToReg => s_MEM_MemToReg, 
				 o_MemWrite => s_MEM_MemWrite,
                 o_WritePCSel => s_MEM_WritePCSel, 
				 o_WriteLUI => s_MEM_WriteLUI, 
				 o_Halt => s_MEM_Halt,
                 o_PC4 => s_MEM_PC4, 
				 o_ALUResult => s_MEM_ALUResult, 
				 o_WriteData => s_MEM_WriteData,
				 o_RdAddr => s_MEM_RdAddr);

    DMem: mem
        generic map(DATA_WIDTH => 32, ADDR_WIDTH => 10)
			port map(clk => iCLK, 
					addr => s_MEM_ALUResult(11 downto 2),
					data => s_MEM_WriteData,
					we => s_MEM_MemWrite, 
					q => s_MEM_ReadData);

    REG_MEM_WB_inst: reg_MEM_WB
        port map(i_CLK => iCLK, 
				 i_RST => iRST,
                 i_RegWrite => s_MEM_RegWrite,
				 i_MemToReg => s_MEM_MemToReg,
				 i_WritePCSel => s_MEM_WritePCSel,
                 i_WriteLUI => s_MEM_WriteLUI, 
				 i_Halt => s_MEM_Halt,
                 i_PC4 => s_MEM_PC4,
				 i_MemData => s_MEM_ReadData,
				 i_ALUResult => s_MEM_ALUResult,
				 i_RdAddr => s_MEM_RdAddr,
                 o_RegWrite => s_WB_RegWrite,
				 o_MemToReg => s_WB_MemToReg, 
				 o_WritePCSel => s_WB_WritePCSel,
                 o_WriteLUI => s_WB_WriteLUI, 
				 o_Halt => s_WB_Halt,
                 o_PC4 => s_WB_PC4, 
				 o_MemData => s_WB_MemData, 
				 o_ALUResult => s_WB_ALUResult, 
				 o_RdAddr => s_WB_RdAddr);

    WriteBackMux1: my_mux2t1_N
		port map(i_S => s_WB_MemToReg,
				i_D0 => s_WB_ALUResult,
				i_D1 => s_WB_MemData,
				o_O => s_WB_Data_Mux1);
    WriteBackMuxJAL: my_mux2t1_N 
		port map(i_S => s_WB_WritePCSel,
				 i_D0 => s_WB_Data_Mux1, 
				 i_D1 => s_WB_PC4,
				 o_O => s_WB_Data_Mux2);
    
    s_WB_FinalData <= s_WB_Data_Mux2;

    oALUOut <= s_IF_PC; 
end architecture structural;