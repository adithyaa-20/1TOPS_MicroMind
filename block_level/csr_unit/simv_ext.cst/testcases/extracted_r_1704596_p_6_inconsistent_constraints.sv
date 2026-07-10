class c_1704596_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704596_6;
    c_1704596_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz0xxxx1zzx01x0z1x0xx00110x11xxxxxxxzxzxxzxxxzxxzxzzxxxzzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
