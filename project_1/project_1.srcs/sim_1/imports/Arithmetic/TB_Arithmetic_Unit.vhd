library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Arithmetic_Unit is
end TB_Arithmetic_Unit;

architecture Behavioral of TB_Arithmetic_Unit is

    component Arithmetic_Unit
        Port (
            A        : in  STD_LOGIC_VECTOR (15 downto 0);
            B        : in  STD_LOGIC_VECTOR (15 downto 0);
            Op       : in  STD_LOGIC_VECTOR (1 downto 0);
            Result   : out STD_LOGIC_VECTOR (15 downto 0);
            Carry    : out STD_LOGIC;
            Overflow : out STD_LOGIC;
            Zero     : out STD_LOGIC;
            Negative : out STD_LOGIC;
            Div_Zero : out STD_LOGIC
        );
    end component;

    signal A_tb        : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal B_tb        : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal Op_tb       : STD_LOGIC_VECTOR (1 downto 0) := "00";
    signal Result_tb   : STD_LOGIC_VECTOR (15 downto 0);
    signal Carry_tb    : STD_LOGIC;
    signal Overflow_tb : STD_LOGIC;
    signal Zero_tb     : STD_LOGIC;
    signal Negative_tb : STD_LOGIC;
    signal Div_Zero_tb : STD_LOGIC;

begin

    UUT : Arithmetic_Unit
        port map (
            A        => A_tb,
            B        => B_tb,
            Op       => Op_tb,
            Result   => Result_tb,
            Carry    => Carry_tb,
            Overflow => Overflow_tb,
            Zero     => Zero_tb,
            Negative => Negative_tb,
            Div_Zero => Div_Zero_tb
        );

    stim_proc : process
        procedure check_case (
            op_val  : STD_LOGIC_VECTOR (1 downto 0);
            a_val   : integer;
            b_val   : integer;
            exp_res : STD_LOGIC_VECTOR (15 downto 0);
            exp_c   : STD_LOGIC;
            exp_v   : STD_LOGIC;
            exp_z   : STD_LOGIC;
            exp_n   : STD_LOGIC;
            exp_dz  : STD_LOGIC;
            label_s : string
        ) is
        begin
            Op_tb <= op_val;
            A_tb  <= std_logic_vector(to_signed(a_val, 16));
            B_tb  <= std_logic_vector(to_signed(b_val, 16));
            wait for 20 ns;
            assert (Result_tb = exp_res and
                    Carry_tb = exp_c and
                    Overflow_tb = exp_v and
                    Zero_tb = exp_z and
                    Negative_tb = exp_n and
                    Div_Zero_tb = exp_dz)
                report "TB_Arithmetic_Unit failed: " & label_s
                severity error;
        end procedure;
    begin
        check_case("00", 1000, 234, std_logic_vector(to_signed(1234, 16)), '0', '0', '0', '0', '0', "ADD 1000 + 234");
        check_case("00", 32767, 1, x"8000", '0', '1', '0', '1', '0', "ADD 32767 + 1 overflow");
        check_case("01", 1000, 1000, x"0000", '1', '0', '1', '0', '0', "SUB 1000 - 1000");
        check_case("01", 5, 12, std_logic_vector(to_signed(-7, 16)), '0', '0', '0', '1', '0', "SUB 5 - 12");
        check_case("10", -12, 10, std_logic_vector(to_signed(-120, 16)), '0', '0', '0', '1', '0', "MUL -12 * 10");
        check_case("10", 300, 300, x"5F90", '0', '1', '0', '0', '0', "MUL 300 * 300 overflow");
        check_case("11", -25, 4, std_logic_vector(to_signed(-6, 16)), '0', '0', '0', '1', '0', "DIV -25 / 4");
        check_case("11", 50, 0, x"0000", '0', '0', '0', '0', '1', "DIV 50 / 0");
        check_case("11", -32768, -1, x"8000", '0', '1', '0', '1', '0', "DIV -32768 / -1 overflow");

        report "TB_Arithmetic_Unit completed successfully" severity note;
        wait;
    end process;

end Behavioral;
