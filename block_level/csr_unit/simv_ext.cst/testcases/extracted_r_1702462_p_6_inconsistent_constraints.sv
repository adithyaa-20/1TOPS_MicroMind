class c_1702462_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702462_6;
    c_1702462_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzz0z0zzx1z101z01100xx1z11000zzzxxzxxzxxxxzxzxzzzxzxzzxzzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
