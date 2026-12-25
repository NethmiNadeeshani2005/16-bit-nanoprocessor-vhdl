library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_PC_Control is
end TB_PC_Control;

architecture Behavioral of TB_PC_Control is

    component PC_Control
        Port (
            PC_Curr       : in  STD_LOGIC_VECTOR (2 downto 0);
            Branch_PC     : in  STD_LOGIC_VECTOR (2 downto 0);
            Branch_Offset : in  STD_LOGIC_VECTOR (2 downto 0);
            Branch_Taken  : in  STD_LOGIC;
            Jump_Taken    : in  STD_LOGIC;
            Jump_Addr     : in  STD_LOGIC_VECTOR (2 downto 0);
            PC_Seq        : out STD_LOGIC_VECTOR (2 downto 0);
            PC_Next       : out STD_LOGIC_VECTOR (2 downto 0)
        );
    end component;

    signal PC_Curr_tb       : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal Branch_PC_tb     : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal Branch_Offset_tb : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal Branch_Taken_tb  : STD_LOGIC := '0';
    signal Jump_Taken_tb    : STD_LOGIC := '0';
    signal Jump_Addr_tb     : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal PC_Seq_tb        : STD_LOGIC_VECTOR (2 downto 0);
    signal PC_Next_tb       : STD_LOGIC_VECTOR (2 downto 0);

begin

    UUT : PC_Control
        port map (
            PC_Curr       => PC_Curr_tb,
            Branch_PC     => Branch_PC_tb,
            Branch_Offset => Branch_Offset_tb,
            Branch_Taken  => Branch_Taken_tb,
            Jump_Taken    => Jump_Taken_tb,
            Jump_Addr     => Jump_Addr_tb,
            PC_Seq        => PC_Seq_tb,
            PC_Next       => PC_Next_tb
        );

    stim_proc : process
        procedure check_case (
            pc_c      : STD_LOGIC_VECTOR (2 downto 0);
            br_pc     : STD_LOGIC_VECTOR (2 downto 0);
            br_off    : STD_LOGIC_VECTOR (2 downto 0);
            br_t      : STD_LOGIC;
            jmp_t     : STD_LOGIC;
            jmp_a     : STD_LOGIC_VECTOR (2 downto 0);
            exp_seq   : STD_LOGIC_VECTOR (2 downto 0);
            exp_next  : STD_LOGIC_VECTOR (2 downto 0);
            label_s   : string
        ) is
        begin
            PC_Curr_tb       <= pc_c;
            Branch_PC_tb     <= br_pc;
            Branch_Offset_tb <= br_off;
            Branch_Taken_tb  <= br_t;
            Jump_Taken_tb    <= jmp_t;
            Jump_Addr_tb     <= jmp_a;
            wait for 20 ns;
            assert (PC_Seq_tb = exp_seq and PC_Next_tb = exp_next)
                report "TB_PC_Control failed: " & label_s
                severity error;
        end procedure;
    begin
        for idx in 0 to 7 loop
            check_case(
                std_logic_vector(to_unsigned(idx, 3)),
                "000", "000", '0', '0', "000",
                std_logic_vector(to_unsigned((idx + 1) mod 8, 3)),
                std_logic_vector(to_unsigned((idx + 1) mod 8, 3)),
                "Sequential PC=" & integer'image(idx)
            );
        end loop;

        check_case("011", "001", "010", '1', '0', "000", "100", "100", "Branch forward: 1+1+2=4");
        check_case("101", "011", "000", '1', '0', "000", "110", "100", "Branch offset 0: 3+1+0=4");
        check_case("110", "100", "101", '1', '0', "000", "111", "010", "Branch backward -3: 4+1-3=2");
        check_case("011", "001", "100", '1', '0', "000", "100", "110", "Branch wrap backward -4: 1+1-4=6");
        check_case("000", "110", "011", '1', '0', "000", "001", "010", "Branch wrap forward +3: 6+1+3=2");
        check_case("010", "000", "011", '0', '0', "111", "011", "011", "Branch not taken");

        check_case("010", "000", "000", '0', '1', "101", "011", "101", "Jump to 5");
        check_case("111", "000", "000", '0', '1', "000", "000", "000", "Jump to 0");
        check_case("010", "001", "010", '1', '1', "111", "011", "111", "Jump priority over branch");

        report "TB_PC_Control completed successfully" severity note;
        wait;
    end process;

end Behavioral;
