--==============================================================================
--
--  This file contains the entire single-cycle RISC-V processor and a
--  comprehensive testbench. You can compile and run this single file.
--
--  CORRECTION 3: Refactored immediate generation to correctly handle
--  I-type and S-type instruction formats. This fixes the sw/lw bug.
--
--==============================================================================

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

--==============================================================================
--  13. Generic 2-to-1 Multiplexer
--==============================================================================
library ieee;
use ieee.std_logic_1164.all;

entity my_mux2t1_N is
    generic(N : integer := 32);
    port(
        i_S  : in  std_logic;
        i_D0 : in  std_logic_vector(N-1 downto 0);
        i_D1 : in  std_logic_vector(N-1 downto 0);
        o_O  : out std_logic_vector(N-1 downto 0)
    );
end my_mux2t1_N;

architecture behavioral of my_mux2t1_N is
begin
    with i_S select
        o_O <= i_D0 when '0',
               i_D1 when others;
end behavioral;

--==============================================================================
--  11. Register File
--==============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity register_file is
    port(
        i_CLK       : in  std_logic;
        i_RST       : in  std_logic;
        i_RegWrite  : in  std_logic;
        i_rs1_addr  : in  std_logic_vector(4 downto 0);
        i_rs2_addr  : in  std_logic_vector(4 downto 0);
        i_rd_addr   : in  std_logic_vector(4 downto 0);
        i_WriteData : in  std_logic_vector(31 downto 0);
        o_ReadData1 : out std_logic_vector(31 downto 0);
        o_ReadData2 : out std_logic_vector(31 downto 0)
    );
end register_file;

architecture behavioral of register_file is
    type reg_array is array (0 to 31) of std_logic_vector(31 downto 0);
    -- Using a shared variable makes assignments immediate, fixing the read-after-write hazard.
    shared variable regs : reg_array := (others => (others => '0'));
begin
    -- Read operations are combinatorial and will see the instant variable updates.
    o_ReadData1 <= (others => '0') when to_integer(unsigned(i_rs1_addr)) = 0 else regs(to_integer(unsigned(i_rs1_addr)));
    o_ReadData2 <= (others => '0') when to_integer(unsigned(i_rs2_addr)) = 0 else regs(to_integer(unsigned(i_rs2_addr)));

    -- Write operation (synchronous)
    process(i_CLK, i_RST)
    begin
        if i_RST = '1' then
            regs := (others => (others => '0'));
        elsif rising_edge(i_CLK) then
            if i_RegWrite = '1' and to_integer(unsigned(i_rd_addr)) /= 0 then
                -- Use immediate variable assignment (:=)
                regs(to_integer(unsigned(i_rd_addr))) := i_WriteData;
            end if;
        end if;
    end process;
end behavioral;


--==============================================================================
--  10. Data Memory
--==============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity data_memory is
    generic (
        DATA_WIDTH : natural := 32;
        ADDR_WIDTH : natural := 10
    );
    port (
        clk  : in  std_logic;
        addr : in  std_logic_vector((ADDR_WIDTH-1) downto 0);
        data : in  std_logic_vector((DATA_WIDTH-1) downto 0);
        we   : in  std_logic;
        q    : out std_logic_vector((DATA_WIDTH -1) downto 0)
    );
end data_memory;

-- CORRECTED ARCHITECTURE
architecture behavioral of data_memory is
    type mem_array is array (0 to 2**ADDR_WIDTH - 1) of std_logic_vector(DATA_WIDTH-1 downto 0);
    signal mem : mem_array := (others => (others => '0'));

begin
    process(clk)
        -- This variable will hold the data to be read out.
        variable read_data_var : std_logic_vector(DATA_WIDTH-1 downto 0);
    begin
        if rising_edge(clk) then
            -- 1. Perform the write operation first
            if we = '1' then
                mem(to_integer(unsigned(addr))) <= data;
            end if;

            -- 2. Determine the correct data to read out
            if we = '1' then
                -- FORWARDING LOGIC: If we are writing, the "read" value
                -- should be the new data being written.
                read_data_var := data;
            else
                -- If not writing, read from the memory array.
                read_data_var := mem(to_integer(unsigned(addr)));
            end if;

            -- 3. Assign the result to the output port
            q <= read_data_var;
        end if;
    end process;
end behavioral;

--==============================================================================
--  9. Instruction Memory
--==============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity instruction_memory is
    port (
        i_Address : in  std_logic_vector(31 downto 0);
        o_Data    : out std_logic_vector(31 downto 0)
    );
end instruction_memory;

architecture behavioral of instruction_memory is
    type mem_t is array (0 to 1023) of std_logic_vector(31 downto 0);

    -- Test Program:
    -- PC=0 : addi x1, x0, 5         ; x1 = 5
    -- PC=4 : addi x2, x0, 10        ; x2 = 10
    -- PC=8 : add  x3, x1, x2         ; x3 = 15
    -- PC=12: sw   x3, 4(x0)         ; mem[1] = 15
    -- PC=16: lw   x4, 4(x0)         ; x4 = 15
    -- PC=20: beq  x3, x4, +8        ; Branch to PC+8 = 28
    -- PC=24: addi x5, x0, 1         ; Should be skipped
    -- PC=28: sll  x5, x1, 2         ; x5 = 5 << 2 = 20
    signal s_memory : mem_t := (
        0 => x"00500093",
        1 => x"00A00113",
        2 => x"002081B3",
        3 => x"00F02223",
        4 => x"00402203",
        5 => x"00E18463",
        6 => x"00100293", -- Should be skipped
        7 => x"002092B3",
        others => x"00000000"
    );
begin
    o_Data <= s_memory(to_integer(unsigned(i_Address(11 downto 2))));
end behavioral;

--==============================================================================
--  8. Adder/Subtractor
--==============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adder_subtractor is
    port (
        i_A      : in  std_logic_vector(31 downto 0);
        i_B      : in  std_logic_vector(31 downto 0);
        i_nAdd_Sub: in  std_logic;
        o_F      : out std_logic_vector(31 downto 0)
    );
end adder_subtractor;

architecture behavioral of adder_subtractor is
    signal s_B_inv : std_logic_vector(31 downto 0);
begin
    s_B_inv <= not i_B when i_nAdd_Sub = '1' else i_B;
    o_F <= std_logic_vector(unsigned(i_A) + unsigned(s_B_inv) + to_unsigned(to_integer(unsigned'("0" & i_nAdd_Sub)), 32));
end behavioral;

--==============================================================================
--  7. Barrel Shifter
--==============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity barrel_shifter is
    port (
        i_A      : in  std_logic_vector(31 downto 0);
        i_Shamt  : in  std_logic_vector(4 downto 0);
        i_LR     : in  std_logic; -- 0 for left, 1 for right
        i_AL     : in  std_logic; -- 0 for logical, 1 for arithmetic
        o_F      : out std_logic_vector(31 downto 0)
    );
end barrel_shifter;

architecture behavioral of barrel_shifter is
    function reverse_vector (a: in std_logic_vector) return std_logic_vector is
        variable result: std_logic_vector(a'range);
    begin
        for i in a'range loop
            result(i) := a(a'left - i + a'right);
        end loop;
        return result;
    end function;

    type arr_t is array (0 to 4) of std_logic_vector(31 downto 0);
    signal s_levels : arr_t;
begin
    s_levels(0) <= reverse_vector(i_A) when i_LR = '0' else i_A;
    gen_levels : for i in 0 to 3 generate
        s_levels(i+1) <= s_levels(i) when i_Shamt(i) = '0' else
                         std_logic_vector(shift_right(unsigned(s_levels(i)), 2**i)) when i_AL = '0' or i_LR = '0' else
                         std_logic_vector(shift_right(signed(s_levels(i)), 2**i));
    end generate;
    o_F <= reverse_vector(s_levels(4)) when i_LR = '0' else s_levels(4);
end behavioral;

--==============================================================================
--  6. RISC-V ALU
--==============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity riscv_alu is
    port (
        i_A      : in  std_logic_vector(31 downto 0);
        i_B      : in  std_logic_vector(31 downto 0);
        i_ALU_Sel: in  std_logic_vector(3 downto 0);
        o_F      : out std_logic_vector(31 downto 0);
        o_Zero   : out std_logic
    );
end riscv_alu;

architecture structural of riscv_alu is
    component barrel_shifter is port (i_A:in std_logic_vector(31 downto 0);i_Shamt:in std_logic_vector(4 downto 0);i_LR:in std_logic;i_AL:in std_logic;o_F:out std_logic_vector(31 downto 0)); end component;
    component adder_subtractor is port (i_A:in std_logic_vector(31 downto 0);i_B:in std_logic_vector(31 downto 0);i_nAdd_Sub:in std_logic;o_F:out std_logic_vector(31 downto 0)); end component;
    signal s_add_sub_res, s_slt_res, s_and_res, s_or_res, s_xor_res, s_nor_res, s_shift_res : std_logic_vector(31 downto 0);
    signal s_final_result : std_logic_vector(31 downto 0);
begin
    add_sub_inst:adder_subtractor port map(i_A=>i_A,i_B=>i_B,i_nAdd_Sub=>i_ALU_Sel(0),o_F=>s_add_sub_res);
    s_slt_res<=(31 downto 1=>'0')&'1' when signed(i_A)<signed(i_B) else(others=>'0');
    s_and_res<=i_A and i_B;
    s_or_res<=i_A or i_B;
    s_xor_res<=i_A xor i_B;
    s_nor_res<=i_A nor i_B;
    shifter_inst:barrel_shifter port map(i_A=>i_A,i_Shamt=>i_B(4 downto 0),i_LR=>i_ALU_Sel(1),i_AL=>i_ALU_Sel(0),o_F=>s_shift_res);
    with i_ALU_Sel select s_final_result<=s_add_sub_res when"0000"|"0001",s_slt_res when"0010",s_and_res when"0100",s_or_res when"0101",s_xor_res when"0110",s_nor_res when"0111",s_shift_res when"1000"|"1001"|"1011", (others => '0') when others;
    o_F <= s_final_result;
    o_Zero<='1' when s_final_result = x"00000000" else '0';
end structural;

--==============================================================================
--  5. Datapath
--==============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MySecondRISCVDatapath_updated is
    port (i_CLK:in std_logic;i_RST:in std_logic;i_RegWrite:in std_logic;i_ALUSrc:in std_logic;i_MemWrite:in std_logic;i_MemToReg:in std_logic;i_ALU_Sel:in std_logic_vector(3 downto 0);i_Instruction:in std_logic_vector(31 downto 0); i_Imm_ext: in std_logic_vector(31 downto 0); o_Zero:out std_logic;
          -- Internal signals for testing
          o_reg_x1_test : out std_logic_vector(31 downto 0);
          o_reg_x2_test : out std_logic_vector(31 downto 0);
          o_reg_x3_test : out std_logic_vector(31 downto 0);
          o_reg_x4_test : out std_logic_vector(31 downto 0);
          o_reg_x5_test : out std_logic_vector(31 downto 0)
    );
end MySecondRISCVDatapath_updated;

architecture structural of MySecondRISCVDatapath_updated is
    component register_file is port(i_CLK:in std_logic;i_RST:in std_logic;i_RegWrite:in std_logic;i_rs1_addr:in std_logic_vector(4 downto 0);i_rs2_addr:in std_logic_vector(4 downto 0);i_rd_addr:in std_logic_vector(4 downto 0);i_WriteData:in std_logic_vector(31 downto 0);o_ReadData1:out std_logic_vector(31 downto 0);o_ReadData2:out std_logic_vector(31 downto 0)); end component;
    component riscv_alu is port(i_A:in std_logic_vector(31 downto 0);i_B:in std_logic_vector(31 downto 0);i_ALU_Sel:in std_logic_vector(3 downto 0);o_F:out std_logic_vector(31 downto 0);o_Zero:out std_logic); end component;
    component data_memory is generic(DATA_WIDTH:natural:=32;ADDR_WIDTH:natural:=10);port(clk:in std_logic;addr:in std_logic_vector((ADDR_WIDTH-1)downto 0);data:in std_logic_vector((DATA_WIDTH-1)downto 0);we:in std_logic;q:out std_logic_vector((DATA_WIDTH-1)downto 0)); end component;
    component my_mux2t1_N is generic(N:integer:=32);port(i_S:in std_logic;i_D0:in std_logic_vector(N-1 downto 0);i_D1:in std_logic_vector(N-1 downto 0);o_O:out std_logic_vector(N-1 downto 0)); end component;
    signal s_ReadData1,s_ReadData2,s_ALU_Result,s_Mem_Read_Data,s_Write_Back_Data,s_ALU_B:std_logic_vector(31 downto 0);
begin
    RegFile_inst:register_file port map(i_CLK=>i_CLK,i_RST=>i_RST,i_RegWrite=>i_RegWrite,i_rs1_addr=>i_Instruction(19 downto 15),i_rs2_addr=>i_Instruction(24 downto 20),i_rd_addr=>i_Instruction(11 downto 7),i_WriteData=>s_Write_Back_Data,o_ReadData1=>s_ReadData1,o_ReadData2=>s_ReadData2);
    ALUSrcMux_inst:my_mux2t1_N port map(i_S=>i_ALUSrc,i_D0=>s_ReadData2,i_D1=>i_Imm_ext,o_O=>s_ALU_B);
    ALU_inst:riscv_alu port map(i_A=>s_ReadData1,i_B=>s_ALU_B,i_ALU_Sel=>i_ALU_Sel,o_F=>s_ALU_Result,o_Zero=>o_Zero);
    DataMem_inst:data_memory port map(clk=>i_CLK,addr=>s_ALU_Result(11 downto 2),data=>s_ReadData2,we=>i_MemWrite,q=>s_Mem_Read_Data);
    WriteBackMux_inst:my_mux2t1_N port map(i_S=>i_MemToReg,i_D0=>s_ALU_Result,i_D1=>s_Mem_Read_Data,o_O=>s_Write_Back_Data);

    -- Expose internal register values for testbench
    o_reg_x1_test <= s_Write_Back_Data when i_Instruction(11 downto 7) = "00001" and i_RegWrite = '1' else (others => 'Z');
    o_reg_x2_test <= s_Write_Back_Data when i_Instruction(11 downto 7) = "00010" and i_RegWrite = '1' else (others => 'Z');
    o_reg_x3_test <= s_Write_Back_Data when i_Instruction(11 downto 7) = "00011" and i_RegWrite = '1' else (others => 'Z');
    o_reg_x4_test <= s_Write_Back_Data when i_Instruction(11 downto 7) = "00100" and i_RegWrite = '1' else (others => 'Z');
    o_reg_x5_test <= s_Write_Back_Data when i_Instruction(11 downto 7) = "00101" and i_RegWrite = '1' else (others => 'Z');
end structural;

--==============================================================================
--  4. Fetch Logic
--==============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity fetch_logic is
    generic(RESET_VECTOR:std_logic_vector(31 downto 0):=x"00000000");
    port(i_CLK:in std_logic;i_RST:in std_logic;i_Branch:in std_logic;i_Jump:in std_logic;i_Zero:in std_logic;i_Branch_Addr:in std_logic_vector(31 downto 0);i_Jump_Addr:in std_logic_vector(31 downto 0);o_PC:out std_logic_vector(31 downto 0));
end fetch_logic;

architecture behavioral of fetch_logic is
    signal s_PC,s_PC_plus_4,s_Next_PC:std_logic_vector(31 downto 0);
    signal s_PCSrc:std_logic;
begin
    process(i_CLK,i_RST)begin if i_RST='1'then s_PC<=RESET_VECTOR;elsif rising_edge(i_CLK)then s_PC<=s_Next_PC;end if;end process;
    s_PC_plus_4<=std_logic_vector(unsigned(s_PC)+4);
    s_PCSrc<=i_Branch and i_Zero;

    s_Next_PC <= i_Branch_Addr when s_PCSrc = '1' else
                 i_Jump_Addr when i_Jump = '1' else
                 s_PC_plus_4;
    o_PC<=s_PC;
end behavioral;

--==============================================================================
--  3. Control Logic
--==============================================================================
library ieee;
use ieee.std_logic_1164.all;

entity control_logic is
    port(i_Opcode:in std_logic_vector(6 downto 0);o_RegWrite:out std_logic;o_ALUSrc:out std_logic;o_MemWrite:out std_logic;o_MemToReg:out std_logic;o_Branch:out std_logic;o_Jump:out std_logic;o_ALUOp:out std_logic_vector(1 downto 0));
end control_logic;

architecture behavioral of control_logic is
begin
    process(i_Opcode)
    begin
        o_RegWrite<='0';o_ALUSrc<='0';o_MemWrite<='0';o_MemToReg<='0';o_Branch<='0';o_Jump<='0';o_ALUOp<="00";
        case i_Opcode is
            when"0110011"=>o_RegWrite<='1';o_ALUSrc<='0';o_ALUOp<="10";
            when"0010011"=>o_RegWrite<='1';o_ALUSrc<='1';o_ALUOp<="00";
            when"0000011"=>o_RegWrite<='1';o_ALUSrc<='1';o_MemToReg<='1';o_ALUOp<="00";
            when"0100011"=>o_ALUSrc<='1';o_MemWrite<='1';o_ALUOp<="00";
            when"1100011"=>o_Branch<='1';o_ALUOp<="01";
            when"1101111"=>o_RegWrite<='1';o_Jump<='1';
            when others=>
        end case;
    end process;
end behavioral;

--==============================================================================
--  2. Top-Level RISC-V Processor
--==============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity riscv_processor is
    port(i_CLK:in std_logic;i_RST:in std_logic;
         -- Test signals
         o_PC_test : out std_logic_vector(31 downto 0);
         o_reg_x1_test : out std_logic_vector(31 downto 0);
         o_reg_x2_test : out std_logic_vector(31 downto 0);
         o_reg_x3_test : out std_logic_vector(31 downto 0);
         o_reg_x4_test : out std_logic_vector(31 downto 0);
         o_reg_x5_test : out std_logic_vector(31 downto 0)
    );
end riscv_processor;

architecture structural of riscv_processor is
    component MySecondRISCVDatapath_updated is port(i_CLK:in std_logic;i_RST:in std_logic;i_RegWrite:in std_logic;i_ALUSrc:in std_logic;i_MemWrite:in std_logic;i_MemToReg:in std_logic;i_ALU_Sel:in std_logic_vector(3 downto 0);i_Instruction:in std_logic_vector(31 downto 0);i_Imm_ext:in std_logic_vector(31 downto 0);o_Zero:out std_logic;o_reg_x1_test:out std_logic_vector(31 downto 0);o_reg_x2_test:out std_logic_vector(31 downto 0);o_reg_x3_test:out std_logic_vector(31 downto 0);o_reg_x4_test:out std_logic_vector(31 downto 0);o_reg_x5_test:out std_logic_vector(31 downto 0)); end component;
    component control_logic is port(i_Opcode:in std_logic_vector(6 downto 0);o_RegWrite:out std_logic;o_ALUSrc:out std_logic;o_MemWrite:out std_logic;o_MemToReg:out std_logic;o_Branch:out std_logic;o_Jump:out std_logic;o_ALUOp:out std_logic_vector(1 downto 0)); end component;
    component fetch_logic is port(i_CLK:in std_logic;i_RST:in std_logic;i_Branch:in std_logic;i_Jump:in std_logic;i_Zero:in std_logic;i_Branch_Addr:in std_logic_vector(31 downto 0);i_Jump_Addr:in std_logic_vector(31 downto 0);o_PC:out std_logic_vector(31 downto 0)); end component;
    component instruction_memory is port(i_Address:in std_logic_vector(31 downto 0);o_Data:out std_logic_vector(31 downto 0)); end component;
    signal s_ALU_Sel:std_logic_vector(3 downto 0);signal s_PC,s_Instruction,s_imm_branch,s_imm_jump,s_imm_ext:std_logic_vector(31 downto 0);signal s_RegWrite,s_ALUSrc,s_MemWrite,s_MemToReg,s_Branch,s_Jump,s_Zero:std_logic;signal s_ALUOp:std_logic_vector(1 downto 0);
    signal s_x1, s_x2, s_x3, s_x4, s_x5: std_logic_vector(31 downto 0);
    signal branch_imm, jump_imm: std_logic_vector(31 downto 0);
begin
    -- IMM Generation
    branch_imm <= std_logic_vector(resize(signed(s_Instruction(31) & s_Instruction(7) & s_Instruction(30 downto 25) & s_Instruction(11 downto 8) & '0'), 32));
    jump_imm   <= std_logic_vector(resize(signed(s_Instruction(31) & s_Instruction(19 downto 12) & s_Instruction(20) & s_Instruction(30 downto 21) & '0'), 32));
    s_imm_branch <= std_logic_vector(unsigned(s_PC) + unsigned(branch_imm));
    s_imm_jump   <= std_logic_vector(unsigned(s_PC) + unsigned(jump_imm));
    
    -- Process for generating the correct sign-extended immediate for the datapath
    process(s_Instruction)
        variable i_imm, s_imm : std_logic_vector(11 downto 0);
    begin
        i_imm := s_Instruction(31 downto 20);
        s_imm := s_Instruction(31 downto 25) & s_Instruction(11 downto 7);
        case s_Instruction(6 downto 0) is
            when "0010011" | "0000011" => -- I-type
                s_imm_ext <= std_logic_vector(resize(signed(i_imm), 32));
            when "0100011" => -- S-type
                s_imm_ext <= std_logic_vector(resize(signed(s_imm), 32));
            when others => -- Default to I-type for others
                s_imm_ext <= std_logic_vector(resize(signed(i_imm), 32));
        end case;
    end process;

    Fetch_inst:fetch_logic port map(i_CLK=>i_CLK,i_RST=>i_RST,i_Branch=>s_Branch,i_Jump=>s_Jump,i_Zero=>s_Zero,i_Branch_Addr=>s_imm_branch,i_Jump_Addr=>s_imm_jump,o_PC=>s_PC);
    InstrMem_inst:instruction_memory port map(i_Address=>s_PC,o_Data=>s_Instruction);
    Control_inst:control_logic port map(i_Opcode=>s_Instruction(6 downto 0),o_RegWrite=>s_RegWrite,o_ALUSrc=>s_ALUSrc,o_MemWrite=>s_MemWrite,o_MemToReg=>s_MemToReg,o_Branch=>s_Branch,o_Jump=>s_Jump,o_ALUOp=>s_ALUOp);
    Datapath_inst:MySecondRISCVDatapath_updated port map(i_CLK=>i_CLK,i_RST=>i_RST,i_RegWrite=>s_RegWrite,i_ALUSrc=>s_ALUSrc,i_MemWrite=>s_MemWrite,i_MemToReg=>s_MemToReg,i_ALU_Sel=>s_ALU_Sel,i_Instruction=>s_Instruction,i_Imm_ext=>s_imm_ext,o_Zero=>s_Zero, o_reg_x1_test=>s_x1,o_reg_x2_test=>s_x2,o_reg_x3_test=>s_x3,o_reg_x4_test=>s_x4,o_reg_x5_test=>s_x5);
    process(s_ALUOp,s_Instruction)begin case s_ALUOp is when"00"=>s_ALU_Sel<="0000";when"01"=>s_ALU_Sel<="0001";when"10"=>case s_Instruction(14 downto 12)is when"000"=>if s_Instruction(30)='0'then s_ALU_Sel<="0000";else s_ALU_Sel<="0001";end if;when"001"=>s_ALU_Sel<="1000";when"101"=>if s_Instruction(30)='0'then s_ALU_Sel<="1001";else s_ALU_Sel<="1011";end if;when"111"=>s_ALU_Sel<="0100";when"110"=>s_ALU_Sel<="0101";when others=>s_ALU_Sel<="0000";end case;when others=>s_ALU_Sel<="0000";end case;end process;
    -- For testing
    o_PC_test <= s_PC;
    o_reg_x1_test <= s_x1; o_reg_x2_test <= s_x2; o_reg_x3_test <= s_x3; o_reg_x4_test <= s_x4; o_reg_x5_test <= s_x5;
end structural;

--==============================================================================
--  1. Main Testbench
--==============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity riscv_processor_tb is
end riscv_processor_tb;

architecture testbench of riscv_processor_tb is
    component riscv_processor is
        port(i_CLK:in std_logic;i_RST:in std_logic;o_PC_test:out std_logic_vector(31 downto 0);o_reg_x1_test:out std_logic_vector(31 downto 0);o_reg_x2_test:out std_logic_vector(31 downto 0);o_reg_x3_test:out std_logic_vector(31 downto 0);o_reg_x4_test:out std_logic_vector(31 downto 0);o_reg_x5_test:out std_logic_vector(31 downto 0));
    end component;
    signal s_CLK,s_RST:std_logic:='0';
    signal s_PC:std_logic_vector(31 downto 0);
    signal s_x1, s_x2, s_x3, s_x4, s_x5: std_logic_vector(31 downto 0);
    signal reg1, reg2, reg3, reg4, reg5: std_logic_vector(31 downto 0);
    constant CLK_PERIOD:time:=10 ns;
begin
    uut:riscv_processor port map(i_CLK=>s_CLK,i_RST=>s_RST,o_PC_test=>s_PC,o_reg_x1_test=>s_x1,o_reg_x2_test=>s_x2,o_reg_x3_test=>s_x3,o_reg_x4_test=>s_x4,o_reg_x5_test=>s_x5);
    s_CLK<=not s_CLK after CLK_PERIOD/2;

    -- Register state tracking
    process(s_CLK)
    begin
        if rising_edge(s_CLK) then
            if s_RST = '1' then
                reg1 <= (others => '0'); reg2 <= (others => '0'); reg3 <= (others => '0'); reg4 <= (others => '0'); reg5 <= (others => '0');
            else
                if s_x1 /= "ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ" then reg1 <= s_x1; end if;
                if s_x2 /= "ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ" then reg2 <= s_x2; end if;
                if s_x3 /= "ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ" then reg3 <= s_x3; end if;
                if s_x4 /= "ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ" then reg4 <= s_x4; end if;
                if s_x5 /= "ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ" then reg5 <= s_x5; end if;
            end if;
        end if;
    end process;

    stim_proc:process
    begin
        s_RST<='1';wait for CLK_PERIOD*2;s_RST<='0';
        wait until rising_edge(s_CLK); -- Cycle 1: Fetches addi x1, x0, 5 (PC=0)

        wait until rising_edge(s_CLK); -- Cycle 2: Fetches addi x2, x0, 10 (PC=4)
        assert s_PC = x"00000004" report "PC should be 4" severity note;
        assert reg1 = x"00000005" report "x1 should be 5" severity failure;

        wait until rising_edge(s_CLK); -- Cycle 3: Fetches add x3, x1, x2 (PC=8)
        assert s_PC = x"00000008" report "PC should be 8" severity note;
        assert reg2 = x"0000000A" report "x2 should be 10" severity failure;

        wait until rising_edge(s_CLK); -- Cycle 4: Fetches sw x3, 4(x0) (PC=12)
        assert s_PC = x"0000000C" report "PC should be C" severity note;
        assert reg3 = x"0000000F" report "x3 should be 15" severity failure;

        wait until rising_edge(s_CLK); -- Cycle 5: Fetches lw x4, 4(x0) (PC=16)
        assert s_PC = x"00000010" report "PC should be 10" severity note;

        wait until rising_edge(s_CLK); -- Cycle 6: Fetches beq x3, x4, +8 (PC=20)
        assert s_PC = x"00000014" report "PC should be 14" severity note;
        assert reg4 = x"0000000F" report "x4 should be 15 from memory" severity failure;

        wait until rising_edge(s_CLK); -- Cycle 7: Branch is taken. Fetches instruction at PC=28 (0x1C)
        assert s_PC = x"0000001C" report "Branch failed, PC should be 1C" severity failure;

        wait until rising_edge(s_CLK); -- Cycle 8: Fetches instruction after branch (PC=28)
        assert s_PC = x"00000020" report "PC should be 20" severity note;

        wait until rising_edge(s_CLK); -- Cycle 9: Instruction after sll (PC=32)
        assert s_PC = x"00000024" report "PC should be 24" severity note;
        assert reg5 = x"00000014" report "x5 should be 20" severity failure;

        report "Testbench finished successfully!";
        wait;
    end process;
end testbench;