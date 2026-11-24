library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all; -- For to_unsigned, std_logic_vector conversions

entity tb_alu is
end entity tb_alu;

architecture testbench of tb_alu is
    -- Constants
    constant N : integer := 32;
    constant CLK_PERIOD : time := 10 ns;
    
    -- Component Declaration
    component riscv_alu is
        generic (N : integer := 32);
        port (
            i_A           : in  std_logic_vector(N-1 downto 0);
            i_B           : in  std_logic_vector(N-1 downto 0);
            i_Imm         : in  std_logic_vector(N-1 downto 0);
            i_ALUSrc      : in  std_logic;
            i_ALU_Control : in  std_logic_vector(3 downto 0);
            o_Result      : out std_logic_vector(N-1 downto 0);
            o_Zero        : out std_logic
        );
    end component;
    
    -- Control constants from ALU
    constant ALU_ADD : std_logic_vector(3 downto 0) := "0000";
    constant ALU_SUB : std_logic_vector(3 downto 0) := "0001";
    constant ALU_SLT : std_logic_vector(3 downto 0) := "0010";
    constant ALU_AND : std_logic_vector(3 downto 0) := "0011";
    constant ALU_OR  : std_logic_vector(3 downto 0) := "0100";
    constant ALU_XOR : std_logic_vector(3 downto 0) := "0101";
    constant ALU_NOR : std_logic_vector(3 downto 0) := "0110";
    constant ALU_SLL : std_logic_vector(3 downto 0) := "0111";
    constant ALU_SRL : std_logic_vector(3 downto 0) := "1000";
    constant ALU_SRA : std_logic_vector(3 downto 0) := "1001";

    -- Signals to drive the DUT
    signal s_A           : std_logic_vector(N-1 downto 0) := (others => '0');
    signal s_B           : std_logic_vector(N-1 downto 0) := (others => '0');
    signal s_Imm         : std_logic_vector(N-1 downto 0) := (others => '0');
    signal s_ALUSrc      : std_logic := '0';
    signal s_ALU_Control : std_logic_vector(3 downto 0) := (others => '0');
    
    -- Signals to observe from DUT
    signal s_Result      : std_logic_vector(N-1 downto 0);
    signal s_Zero        : std_logic;

begin
    -- Instantiate the ALU (Device Under Test)
    DUT: riscv_alu
        generic map (N => N)
        port map (
            i_A           => s_A,
            i_B           => s_B,
            i_Imm         => s_Imm,
            i_ALUSrc      => s_ALUSrc,
            i_ALU_Control => s_ALU_Control,
            o_Result      => s_Result,
            o_Zero        => s_Zero
        );

    -- Test Process
    stimulus_proc: process
        -- Define test vectors
        constant ZEROS : std_logic_vector(N-1 downto 0) := x"00000000";
        constant ONES  : std_logic_vector(N-1 downto 0) := x"FFFFFFFF"; -- -1
        constant VAL_A : std_logic_vector(N-1 downto 0) := x"0000000A"; -- 10
        constant VAL_B : std_logic_vector(N-1 downto 0) := x"00000005"; -- 5
        constant VAL_C : std_logic_vector(N-1 downto 0) := x"FFFFFFF6"; -- -10
        constant VAL_D : std_logic_vector(N-1 downto 0) := x"00000014"; -- 20
        constant VAL_E : std_logic_vector(N-1 downto 0) := x"80000000"; -- -2^31
        constant VAL_F : std_logic_vector(N-1 downto 0) := x"7FFFFFFF"; -- 2^31 - 1
        
        constant SHAMT_5 : std_logic_vector(N-1 downto 0) := std_logic_vector(to_unsigned(5, 32));
        constant SHAMT_2 : std_logic_vector(N-1 downto 0) := std_logic_vector(to_unsigned(2, 32));
        
        constant SHIFT_A : std_logic_vector(N-1 downto 0) := x"ABCD1234";
        constant SHIFT_B : std_logic_vector(N-1 downto 0) := x"800000F0"; -- Negative num

        -- *** THIS IS THE CORRECT LOCATION FOR THE PROCEDURE ***
        -- Helper procedure to apply test vectors
        procedure apply_test (
            constant test_name : string;
            constant A         : std_logic_vector(N-1 downto 0);
            constant B         : std_logic_vector(N-1 downto 0);
            constant Imm       : std_logic_vector(N-1 downto 0);
            constant ALUSrc    : std_logic;
            constant ALUOp     : std_logic_vector(3 downto 0)
        ) is
        begin
            report "TEST: " & test_name;
            s_A <= A;
            s_B <= B;
            s_Imm <= Imm;
            s_ALUSrc <= ALUSrc;
            s_ALU_Control <= ALUOp;
            wait for CLK_PERIOD;
        end procedure;

    begin -- <-- Process execution starts here
    
        report "Starting ALU Testbench...";
        
        -- R-Type tests (ALUSrc = '0', uses B)
        apply_test("ADD (R) 10 + 5",       VAL_A, VAL_B, ZEROS, '0', ALU_ADD); -- Res: 15
        apply_test("ADD (R) -10 + 10",     VAL_C, VAL_A, ZEROS, '0', ALU_ADD); -- Res: 0 (Zero=1)
        apply_test("SUB (R) 10 - 5",       VAL_A, VAL_B, ZEROS, '0', ALU_SUB); -- Res: 5
        apply_test("SUB (R) 5 - 10",       VAL_B, VAL_A, ZEROS, '0', ALU_SUB); -- Res: -5
        apply_test("SLT (R) 5 < 10",       VAL_B, VAL_A, ZEROS, '0', ALU_SLT); -- Res: 1
        apply_test("SLT (R) 10 < 5",       VAL_A, VAL_B, ZEROS, '0', ALU_SLT); -- Res: 0
        apply_test("SLT (R) 10 < 10",      VAL_A, VAL_A, ZEROS, '0', ALU_SLT); -- Res: 0
        apply_test("SLT (R) -10 < 5",      VAL_C, VAL_B, ZEROS, '0', ALU_SLT); -- Res: 1
        apply_test("SLT (R) 5 < -10",      VAL_B, VAL_C, ZEROS, '0', ALU_SLT); -- Res: 0
        apply_test("SLT (R) min < max",    VAL_E, VAL_F, ZEROS, '0', ALU_SLT); -- Res: 1
        apply_test("SLT (R) max < min",    VAL_F, VAL_E, ZEROS, '0', ALU_SLT); -- Res: 0
        apply_test("AND (R)",              x"FFFF0000", x"00FFFF00", ZEROS, '0', ALU_AND); -- Res: 00FF0000
        apply_test("OR (R)",               x"F0F00000", x"00F0F000", ZEROS, '0', ALU_OR);  -- Res: F0F0F000
        apply_test("XOR (R)",              x"F0F0A5A5", x"FF00FF00", ZEROS, '0', ALU_XOR); -- Res: 0F0F5A5A
        apply_test("NOR (R)",              x"F0000000", x"0F000000", ZEROS, '0', ALU_NOR); -- Res: 00FFFFFF
        apply_test("SLL (R) << 2",         SHIFT_A, SHAMT_2, ZEROS, '0', ALU_SLL); -- Res: x"AF0C48D0"
        apply_test("SRL (R) >> 2 (pos)",   SHIFT_A, SHAMT_2, ZEROS, '0', ALU_SRL); -- Res: x"2AF0C48D"
        apply_test("SRL (R) >> 2 (neg)",   SHIFT_B, SHAMT_2, ZEROS, '0', ALU_SRL); -- Res: x"2000003C"
        apply_test("SRA (R) >> 2 (pos)",   SHIFT_A, SHAMT_2, ZEROS, '0', ALU_SRA); -- Res: x"2AF0C48D"
        apply_test("SRA (R) >> 2 (neg)",   SHIFT_B, SHAMT_2, ZEROS, '0', ALU_SRA); -- Res: x"E000003C"
        
        -- I-Type tests (ALUSrc = '1', uses Imm)
        apply_test("ADDI 10 + 20",         VAL_A, ZEROS, VAL_D, '1', ALU_ADD); -- Res: 30
        apply_test("SUBI 20 - 5",          VAL_D, ZEROS, VAL_B, '1', ALU_SUB); -- Not a real inst, but tests ALU path
        apply_test("SLTI 5 < 10",          VAL_B, ZEROS, VAL_A, '1', ALU_SLT); -- Res: 1
        apply_test("SLTI 10 < 5",          VAL_A, ZEROS, VAL_B, '1', ALU_SLT); -- Res: 0
        apply_test("ANDI",                 x"FFFF0000", ZEROS, x"0000F0F0", '1', ALU_AND); -- Res: 00000000
        apply_test("ORI",                  x"F0F00000", ZEROS, x"0000F0F0", '1', ALU_OR);  -- Res: F0F0F0F0
        apply_test("XORI",                 x"F0F0A5A5", ZEROS, x"FF00FF00", '1', ALU_XOR); -- Res: 0F0F5A5A
        apply_test("SLLI << 5",            SHIFT_A, ZEROS, SHAMT_5, '1', ALU_SLL); -- Res: x"5A1A4680"
        apply_test("SRLI >> 5 (neg)",      SHIFT_B, ZEROS, SHAMT_5, '1', ALU_SRL); -- Res: x"04000007"
        apply_test("SRAI >> 5 (neg)",      SHIFT_B, ZEROS, SHAMT_5, '1', ALU_SRA); -- Res: x"FC000007"
        
        report "Finished ALU Testbench.";
        wait;
        
    end process;

end architecture testbench;