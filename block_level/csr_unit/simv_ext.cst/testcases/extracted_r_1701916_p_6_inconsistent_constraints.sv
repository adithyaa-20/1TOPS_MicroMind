class c_1701916_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701916_6;
    c_1701916_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10011x10zx1x0x101010x01xx100z0zxzxxzzxxzxxxxzxxxxzzzzxxxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
