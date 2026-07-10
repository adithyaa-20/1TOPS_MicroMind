class c_1704471_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704471_6;
    c_1704471_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0100x0xx01x1x1010x01xz01zxzx1x1xzzxxxzzxxzzxzzzxxxzxxxxxzxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
