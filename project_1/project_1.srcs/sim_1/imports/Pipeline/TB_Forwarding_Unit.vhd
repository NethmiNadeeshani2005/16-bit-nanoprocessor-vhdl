library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Forwarding_Unit is
end TB_Forwarding_Unit;

architecture Behavioral of TB_Forwarding_Unit is

    component Forwarding_Unit
        Port (
            ID_Reg_Sel1  : in  STD_LOGIC_VECTOR (2 downto 0);
            ID_Reg_Sel2  : in  STD_LOGIC_VECTOR (2 downto 0);
            EX_Reg_Dest  : in  STD_LOGIC_VECTOR (2 downto 0);
            EX_Reg_Write : in  STD_LOGIC;
            Forward_A    : out STD_LOGIC;
            Forward_B    : out STD_LOGIC
        );
    end component;

    signal ID_Reg_Sel1_tb  : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal ID_Reg_Sel2_tb  : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal EX_Reg_Dest_tb  : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal EX_Reg_Write_tb : STD_LOGIC := '0';
    signal Forward_A_tb    : STD_LOGIC;
    signal Forward_B_tb    : STD_LOGIC;

begin

    UUT : Forwarding_Unit
        port map (
            ID_Reg_Sel1  => ID_Reg_Sel1_tb,
            ID_Reg_Sel2  => ID_Reg_Sel2_tb,
            EX_Reg_Dest  => EX_Reg_Dest_tb,
            EX_Reg_Write => EX_Reg_Write_tb,
            Forward_A    => Forward_A_tb,
            Forward_B    => Forward_B_tb
        );

    stim_proc : process
        procedure check_case (
            s1      : STD_LOGIC_VECTOR (2 downto 0);
            s2      : STD_LOGIC_VECTOR (2 downto 0);
            rd      : STD_LOGIC_VECTOR (2 downto 0);
            rw      : STD_LOGIC;
            exp_fa  : STD_LOGIC;
            exp_fb  : STD_LOGIC;
            label_s : string
        ) is
        begin
            ID_Reg_Sel1_tb  <= s1;
            ID_Reg_Sel2_tb  <= s2;
            EX_Reg_Dest_tb  <= rd;
            EX_Reg_Write_tb <= rw;
            wait for 20 ns;
            assert (Forward_A_tb = exp_fa and Forward_B_tb = exp_fb)
                report "TB_Forwarding_Unit failed: " & label_s
                severity error;
        end procedure;
    begin
        check_case("001", "010", "011", '1', '0', '0', "No hazard");
        check_case("001", "010", "001", '1', '1', '0', "Forward A only");
        check_case("001", "010", "010", '1', '0', '1', "Forward B only");
        check_case("101", "101", "101", '1', '1', '1', "Forward both A and B");
        check_case("001", "010", "001", '0', '0', '0', "Write disabled (no forward)");
        check_case("000", "000", "000", '1', '0', '0', "R0 never forwards");
        check_case("111", "000", "111", '1', '1', '0', "R7 forwards A, R0 ignored");

        report "TB_Forwarding_Unit completed successfully" severity note;
        wait;
    end process;

end Behavioral;
