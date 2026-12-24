library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Multiplier_16 is
end TB_Multiplier_16;

architecture Behavioral of TB_Multiplier_16 is

    component Multiplier_16
        Port (
            A        : in  STD_LOGIC_VECTOR (15 downto 0);
            B        : in  STD_LOGIC_VECTOR (15 downto 0);
            P        : out STD_LOGIC_VECTOR (15 downto 0);
            Overflow : out STD_LOGIC;
            Zero     : out STD_LOGIC;
            Negative : out STD_LOGIC
        );
    end component;

    signal A_tb        : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal B_tb        : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal P_tb        : STD_LOGIC_VECTOR (15 downto 0);
    signal Overflow_tb : STD_LOGIC;
    signal Zero_tb     : STD_LOGIC;
    signal Negative_tb : STD_LOGIC;

begin

    UUT : Multiplier_16
        port map (
            A        => A_tb,
            B        => B_tb,
            P        => P_tb,
            Overflow => Overflow_tb,
            Zero     => Zero_tb,
            Negative => Negative_tb
        );

    stim_proc : process
        procedure check_case (
            a_val   : integer;
            b_val   : integer;
            exp_p   : STD_LOGIC_VECTOR (15 downto 0);
            exp_v   : STD_LOGIC;
            exp_z   : STD_LOGIC;
            exp_n   : STD_LOGIC;
            label_s : string
        ) is
        begin
            A_tb <= std_logic_vector(to_signed(a_val, 16));
            B_tb <= std_logic_vector(to_signed(b_val, 16));
            wait for 20 ns;
            assert (P_tb = exp_p and
                    Overflow_tb = exp_v and
                    Zero_tb = exp_z and
                    Negative_tb = exp_n)
                report "TB_Multiplier_16 failed: " & label_s
                severity error;
        end procedure;
    begin
        check_case(0, 12345, x"0000", '0', '1', '0', "0 * 12345");
        check_case(15, 20, std_logic_vector(to_signed(300, 16)), '0', '0', '0', "15 * 20");
        check_case(15, -20, std_logic_vector(to_signed(-300, 16)), '0', '0', '1', "15 * -20");
        check_case(-15, 20, std_logic_vector(to_signed(-300, 16)), '0', '0', '1', "-15 * 20");
        check_case(-15, -20, std_logic_vector(to_signed(300, 16)), '0', '0', '0', "-15 * -20");
        check_case(181, 181, std_logic_vector(to_signed(32761, 16)), '0', '0', '0', "181 * 181 max no-overflow square");
        check_case(-32768, 1, x"8000", '0', '0', '1', "-32768 * 1");
        check_case(182, 182, x"0164", '1', '0', '0', "182 * 182 overflow");
        check_case(200, 200, x"1C40", '1', '0', '0', "200 * 200 overflow");
        check_case(-200, 200, x"E3C0", '1', '0', '1', "-200 * 200 overflow");
        check_case(-32768, -1, x"0000", '1', '1', '0', "-32768 * -1 overflow");
        check_case(-32768, -32768, x"0000", '1', '1', '0', "-32768 * -32768 overflow");

        report "TB_Multiplier_16 completed successfully" severity note;
        wait;
    end process;

end Behavioral;
