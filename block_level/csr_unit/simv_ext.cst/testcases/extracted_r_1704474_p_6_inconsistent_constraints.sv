class c_1704474_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704474_6;
    c_1704474_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx000x1x1zxzx00xx0z1x000110z11z1xzzxzzxxxzzzxzxzzxzzzxzxzzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
