library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Immediate_MUX is
end TB_Immediate_MUX;

architecture Behavioral of TB_Immediate_MUX is

    component Immediate_MUX
        Port (
            Reg_In  : in  STD_LOGIC_VECTOR (15 downto 0);
            Imm_In  : in  STD_LOGIC_VECTOR (15 downto 0);
            Imm_Sel : in  STD_LOGIC;
            Op_Out  : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

    signal Reg_In_tb  : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal Imm_In_tb  : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal Imm_Sel_tb : STD_LOGIC := '0';
    signal Op_Out_tb  : STD_LOGIC_VECTOR (15 downto 0);

begin

    UUT : Immediate_MUX
        port map (
            Reg_In  => Reg_In_tb,
            Imm_In  => Imm_In_tb,
            Imm_Sel => Imm_Sel_tb,
            Op_Out  => Op_Out_tb
        );

    stim_proc : process
        procedure check_case (
            reg_val : STD_LOGIC_VECTOR (15 downto 0);
            imm_val : STD_LOGIC_VECTOR (15 downto 0);
            sel_val : STD_LOGIC;
            exp_out : STD_LOGIC_VECTOR (15 downto 0);
            label_s : string
        ) is
        begin
            Reg_In_tb  <= reg_val;
            Imm_In_tb  <= imm_val;
            Imm_Sel_tb <= sel_val;
            wait for 20 ns;
            assert (Op_Out_tb = exp_out)
                report "TB_Immediate_MUX failed: " & label_s
                severity error;
        end procedure;
    begin
        check_case(x"1234", x"FFFC", '0', x"1234", "Reg selected (R-type)");
        check_case(x"1234", x"FFFC", '1', x"FFFC", "Sign-extended imm6 selected (ADDI)");
        check_case(x"ABCD", x"003F", '0', x"ABCD", "Reg selected over ANDI imm");
        check_case(x"ABCD", x"003F", '1', x"003F", "Zero-extended imm6 selected (ANDI)");
        check_case(x"5555", x"00FF", '1', x"00FF", "Zero-extended imm8 selected (ORI)");
        check_case(x"5555", x"AB00", '1', x"AB00", "Upper immediate selected (LUI)");
        check_case(x"0000", x"0000", '0', x"0000", "All zeros Reg");
        check_case(x"FFFF", x"0000", '1', x"0000", "All zeros Imm");

        report "TB_Immediate_MUX completed successfully" severity note;
        wait;
    end process;

end Behavioral;
