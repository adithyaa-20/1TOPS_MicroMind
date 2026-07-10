class c_1704640_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704640_6;
    c_1704640_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz0x1zz11xzzx0xz10zz01xx10xz01zxxzzxzxzxxxxxxxxzxzzzzzxxxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
