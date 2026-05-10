library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity traffic_controller is
    Port (
        clk    : in  STD_LOGIC;
        reset  : in  STD_LOGIC;
        X      : in  STD_LOGIC;  
        Hwy    : out STD_LOGIC_VECTOR (1 downto 0);
        Cntry  : out STD_LOGIC_VECTOR (1 downto 0)
    );
end traffic_controller;

architecture Behavioral of traffic_controller is

    -- State declaration
    type state_type is (S0, S1, S2, S3, S4);
    signal state, next_state : state_type;

    -- Output encoding
    constant G : STD_LOGIC_VECTOR(1 downto 0) := "00";
    constant Y : STD_LOGIC_VECTOR(1 downto 0) := "01";
    constant R : STD_LOGIC_VECTOR(1 downto 0) := "10";

    -- Delay counter
    signal count : INTEGER := 0;
    constant DELAY : INTEGER := 5; -- Change this to control delay

begin
    process(clk, reset)
    begin
        if reset = '1' then
            state <= S0;
            count <= 0;
        elsif rising_edge(clk) then
            state <= next_state;

            -- Counter logic (only for delay states)
            if (state = S1 or state = S2 or state = S4) then
                if count < DELAY then
                    count <= count + 1;
                else
                    count <= 0;
                end if;
            else
                count <= 0;
            end if;
        end if;
    end process;

    ----------------------------------------------------------------
    -- Next State Logic
    ----------------------------------------------------------------
    process(state, X, count)
    begin
        case state is

            -- Default highway green
            when S0 =>
                if X = '1' then
                    next_state <= S1;
                else
                    next_state <= S0;
                end if;

            -- Highway yellow
            when S1 =>
                if count = DELAY then
                    next_state <= S2;
                else
                    next_state <= S1;
                end if;

            -- All red
            when S2 =>
                if count = DELAY then
                    next_state <= S3;
                else
                    next_state <= S2;
                end if;

            -- Country green
            when S3 =>
                if X = '1' then
                    next_state <= S3;
                else
                    next_state <= S4;
                end if;

            -- Country yellow
            when S4 =>
                if count = DELAY then
                    next_state <= S0;
                else
                    next_state <= S4;
                end if;

        end case;
    end process;

    ----------------------------------------------------------------
    -- Output Logic (Moore FSM)
    ----------------------------------------------------------------
    process(state)
    begin
        case state is
            when S0 =>
                Hwy   <= G;
                Cntry <= R;

            when S1 =>
                Hwy   <= Y;
                Cntry <= R;

            when S2 =>
                Hwy   <= R;
                Cntry <= R;

            when S3 =>
                Hwy   <= R;
                Cntry <= G;

            when S4 =>
                Hwy   <= R;
                Cntry <= Y;
        end case;
    end process;

end Behavioral;