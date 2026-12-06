library IEEE;
use IEEE.std_logic_1164.all;

entity tb_RISCV_processor_hw is
end entity tb_RISCV_processor_hw;

architecture behavioral of tb_RISCV_processor_hw is

    component RISCV_processor_hw is
        generic (N : integer := 32);
        port (
            iCLK, iRST, iInstLd : in std_logic;
            iInstAddr, iInstExt : in std_logic_vector(N-1 downto 0);
            oALUOut : out std_logic_vector(N-1 downto 0)
        );
    end component;

    signal s_CLK, s_RST, s_InstLd : std_logic := '0';
    signal s_InstAddr, s_InstExt, s_ALUOut : std_logic_vector(31 downto 0) := (others => '0');
    constant c_CLK_PERIOD : time := 10 ns;

begin

    uut: RISCV_processor_hw
        port map (
            iCLK => s_CLK, iRST => s_RST, iInstLd => s_InstLd,
            iInstAddr => s_InstAddr, iInstExt => s_InstExt,
            oALUOut => s_ALUOut
        );

    clk_proc: process
    begin
        s_CLK <= '0'; wait for c_CLK_PERIOD/2;
        s_CLK <= '1'; wait for c_CLK_PERIOD/2;
    end process;

    stim_proc: process
    begin
        s_RST <= '1';
        wait for c_CLK_PERIOD;
        s_RST <= '0';
        s_InstLd <= '1';

        -- Program to test Forwarding:
        -- 1. ADDI x1, x0, 10  (Writes 10 to x1)
        s_InstExt <= x"00A00093"; 
        wait for c_CLK_PERIOD;
        
        -- 2. ADDI x2, x0, 20  (Writes 20 to x2)
        s_InstExt <= x"01400113"; 
        wait for c_CLK_PERIOD;
        
        -- 3. ADD x3, x1, x2   (x3 = x1 + x2 = 30)
        -- Triggers Hazard: x1 in WB stage, x2 in MEM stage when ADD is in EX.
        -- Requires Forwarding from both MEM and WB.
        s_InstExt <= x"002081B3"; 
        wait for c_CLK_PERIOD;

        -- 4. Fill with NOPs to let instructions flow
        s_InstExt <= x"00000013";
        wait for c_CLK_PERIOD * 5;

        -- Check waveforms: oALUOut (via WriteBackMux) should eventually show 30 (0x1E)
        
        s_InstLd <= '0';
        wait;
    end process;

end behavioral;