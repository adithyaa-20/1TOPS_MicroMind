class c_1700233_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700233_6;
    c_1700233_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x1x000z1xxzz011xx01xx01010x0xzzzzzzzxzxxzzzzzxzzzzzzxzxzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
