library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_traffic_controller is
end tb_traffic_controller;

architecture Behavioral of tb_traffic_controller is

    -- Component declaration
    component traffic_controller
        Port (
            clk    : in  STD_LOGIC;
            reset  : in  STD_LOGIC;
            X      : in  STD_LOGIC;
            Hwy    : out STD_LOGIC_VECTOR (1 downto 0);
            Cntry  : out STD_LOGIC_VECTOR (1 downto 0)
        );
    end component;

    signal clk    : STD_LOGIC := '0';
    signal reset  : STD_LOGIC := '0';
    signal X      : STD_LOGIC := '0';
    signal Hwy    : STD_LOGIC_VECTOR (1 downto 0);
    signal Cntry  : STD_LOGIC_VECTOR (1 downto 0);

    constant clk_period : time := 10 ns;

begin

    -- Instantiate the DUT (Device Under Test)
    uut: traffic_controller
        port map (
            clk   => clk,
            reset => reset,
            X     => X,
            Hwy   => Hwy,
            Cntry => Cntry
        );

    ----------------------------------------------------------------
    -- Clock Generation
    ----------------------------------------------------------------
    clk_process : process
    begin
        while true loop
            clk <= '0';
            wait for clk_period;
            clk <= '1';
            wait for clk_period;
        end loop;
    end process;

    ----------------------------------------------------------------
    -- Stimulus Process
    ----------------------------------------------------------------
    stim_proc: process
    begin
        -- Apply reset
        reset <= '1';
        wait for 20 ns;
        reset <= '0';

        -- No cars initially (stay in S0)
        X <= '0';
        wait for 100 ns;

        -- Car arrives on country road
        X <= '1';
        wait for 200 ns;

        -- Cars still present (stay in S3)
        X <= '1';
        wait for 200 ns;

        -- Cars leave
        X <= '0';
        wait for 200 ns;

        -- Another car arrives
        X <= '1';
        wait for 150 ns;

        -- End simulation
        wait;
    end process;

end Behavioral;