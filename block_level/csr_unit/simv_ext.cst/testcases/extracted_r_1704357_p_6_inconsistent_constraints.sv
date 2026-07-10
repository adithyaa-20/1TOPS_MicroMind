class c_1704357_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704357_6;
    c_1704357_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0zxx1zx00xzzzx1zzx1xx01011xx1xxzxxxzzxxxxzzzzxzzzzzxzzzzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
