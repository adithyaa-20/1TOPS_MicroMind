class c_1700117_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700117_6;
    c_1700117_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xx0xxxxz1zx0xz00xx1z0xzz10001xxxxzzzxxxxxxzxxzxzzxxxxzxzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
