class c_1701547_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701547_6;
    c_1701547_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xzz1z00x1xx1xx1zx0xx000x01zxz0zxzzzzxzxzxzxzxxxxzxxxxzzxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
