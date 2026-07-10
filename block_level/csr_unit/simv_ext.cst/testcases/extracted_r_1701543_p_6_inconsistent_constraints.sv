class c_1701543_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701543_6;
    c_1701543_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001zx1x0x0010x01x1zxxz1xzz110100zzzzzzxxxzxxxxzzzzzxxxxzxzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
