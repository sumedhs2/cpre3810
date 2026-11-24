library ieee;
use ieee.std_logic_1164.all;

-- Make sure RISCV_types.vhd is compiled into the 'work' library
-- use work.RISCV_types.all; 

entity tb_Control_Logic is
end tb_Control_Logic;

architecture test of tb_Control_Logic is

    -- Component Declaration for the Unit Under Test (UUT)
    component Control_Logic is
        port (
            i_Opcode    : in  std_logic_vector(6 downto 0);
            i_Funct3    : in  std_logic_vector(2 downto 0);
            i_Funct7    : in  std_logic_vector(6 downto 0);
            o_RegWrite  : out std_logic;
            o_ALUSrc    : out std_logic;
            o_nAdd_Sub  : out std_logic;
            o_MemWrite  : out std_logic;
            o_MemToReg  : out std_logic;
            o_Branch    : out std_logic;
            o_PCSrc     : out std_logic
        );
    end component;

    -- RISC-V Opcode Constants
    constant OPCODE_R_TYPE : std_logic_vector(6 downto 0) := "0110011";
    constant OPCODE_I_TYPE : std_logic_vector(6 downto 0) := "0010011"; -- ADDI
    constant OPCODE_LOAD   : std_logic_vector(6 downto 0) := "0000011"; -- LW
    constant OPCODE_STORE  : std_logic_vector(6 downto 0) := "0100011"; -- SW
    constant OPCODE_BRANCH : std_logic_vector(6 downto 0) := "1100011"; -- BEQ

    -- Funct Constants
    constant FUNCT3_ADD_SUB : std_logic_vector(2 downto 0) := "000";
    constant FUNCT3_LW      : std_logic_vector(2 downto 0) := "010";
    constant FUNCT3_SW      : std_logic_vector(2 downto 0) := "010";
    constant FUNCT3_ADDI    : std_logic_vector(2 downto 0) := "000";
    constant FUNCT3_BEQ     : std_logic_vector(2 downto 0) := "000";
    
    constant FUNCT7_ADD     : std_logic_vector(6 downto 0) := "0000000";
    constant FUNCT7_SUB     : std_logic_vector(6 downto 0) := "0100000";

    -- Signals to connect to the UUT
    signal s_Opcode   : std_logic_vector(6 downto 0);
    signal s_Funct3   : std_logic_vector(2 downto 0);
    signal s_Funct7   : std_logic_vector(6 downto 0);
    
    signal s_RegWrite : std_logic;
    signal s_ALUSrc   : std_logic;
    signal s_nAdd_Sub : std_logic;
    signal s_MemWrite : std_logic;
    signal s_MemToReg : std_logic;
    signal s_Branch   : std_logic;
    signal s_PCSrc    : std_logic;

    -- Test signal
    signal s_Test_Done : std_logic := '0';

begin

    -- Instantiate the Unit Under Test (UUT)
    UUT : Control_Logic
        port map (
            i_Opcode    => s_Opcode,
            i_Funct3    => s_Funct3,
            i_Funct7    => s_Funct7,
            o_RegWrite  => s_RegWrite,
            o_ALUSrc    => s_ALUSrc,
            o_nAdd_Sub  => s_nAdd_Sub,
            o_MemWrite  => s_MemWrite,
            o_MemToReg  => s_MemToReg,
            o_Branch    => s_Branch,
            o_PCSrc     => s_PCSrc
        );

    -- Stimulus Process
    stim_proc : process
    begin
        report "Starting Control Logic Testbench...";

        -- Test Case 1: R-type ADD
        report "Testing R-type ADD...";
        s_Opcode <= OPCODE_R_TYPE;
        s_Funct3 <= FUNCT3_ADD_SUB;
        s_Funct7 <= FUNCT7_ADD;
        wait for 10 ns;
        assert (s_RegWrite = '1' and s_ALUSrc = '0' and s_nAdd_Sub = '0' and s_MemWrite = '0' and s_MemToReg = '0' and s_Branch = '0' and s_PCSrc = '0')
            report "R-type ADD test FAILED" severity error;

        -- Test Case 2: R-type SUB
        report "Testing R-type SUB...";
        s_Opcode <= OPCODE_R_TYPE;
        s_Funct3 <= FUNCT3_ADD_SUB;
        s_Funct7 <= FUNCT7_SUB;
        wait for 10 ns;
        assert (s_RegWrite = '1' and s_ALUSrc = '0' and s_nAdd_Sub = '1' and s_MemWrite = '0' and s_MemToReg = '0' and s_Branch = '0' and s_PCSrc = '0')
            report "R-type SUB test FAILED" severity error;

        -- Test Case 3: I-type ADDI
        report "Testing ADDI...";
        s_Opcode <= OPCODE_I_TYPE;
        s_Funct3 <= FUNCT3_ADDI;
        s_Funct7 <= (others => 'X'); -- Funct7 doesn't matter
        wait for 10 ns;
        assert (s_RegWrite = '1' and s_ALUSrc = '1' and s_nAdd_Sub = '0' and s_MemWrite = '0' and s_MemToReg = '0' and s_Branch = '0' and s_PCSrc = '0')
            report "ADDI test FAILED" severity error;

        -- Test Case 4: Load Word (LW)
        report "Testing LW...";
        s_Opcode <= OPCODE_LOAD;
        s_Funct3 <= FUNCT3_LW;
        s_Funct7 <= (others => 'X');
        wait for 10 ns;
        assert (s_RegWrite = '1' and s_ALUSrc = '1' and s_nAdd_Sub = '0' and s_MemWrite = '0' and s_MemToReg = '1' and s_Branch = '0' and s_PCSrc = '0')
            report "LW test FAILED" severity error;

        -- Test Case 5: Store Word (SW)
        report "Testing SW...";
        s_Opcode <= OPCODE_STORE;
        s_Funct3 <= FUNCT3_SW;
        s_Funct7 <= (others => 'X');
        wait for 10 ns;
        assert (s_RegWrite = '0' and s_ALUSrc = '1' and s_nAdd_Sub = '0' and s_MemWrite = '1' and s_MemToReg = '0' and s_Branch = '0' and s_PCSrc = '0')
            report "SW test FAILED" severity error;

        -- Test Case 6: Branch if Equal (BEQ)
        report "Testing BEQ...";
        s_Opcode <= OPCODE_BRANCH;
        s_Funct3 <= FUNCT3_BEQ;
        s_Funct7 <= (others => 'X');
        wait for 10 ns;
        assert (s_RegWrite = '0' and s_ALUSrc = '0' and s_nAdd_Sub = '1' and s_MemWrite = '0' and s_MemToReg = '0' and s_Branch = '1' and s_PCSrc = '1')
            report "BEQ test FAILED" severity error;

        -- Test Case 7: Unknown Opcode
        report "Testing Unknown Opcode...";
        s_Opcode <= "1111111";
        s_Funct3 <= (others => 'X');
        s_Funct7 <= (others => 'X');
        wait for 10 ns;
        assert (s_RegWrite = '0' and s_ALUSrc = '0' and s_nAdd_Sub = '0' and s_MemWrite = '0' and s_MemToReg = '0' and s_Branch = '0' and s_PCSrc = '0')
            report "Unknown Opcode test FAILED" severity error;


        report "Control Logic Testbench Finished.";
        s_Test_Done <= '1';
        wait;
    end process;

end test;