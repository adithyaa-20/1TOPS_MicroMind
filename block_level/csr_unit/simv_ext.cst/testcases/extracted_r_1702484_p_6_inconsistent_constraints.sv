class c_1702484_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702484_6;
    c_1702484_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz00zx1zxz1z1zz1z0001xzxx1zxx011xzxzxzxzzxxxzzxxxxzzxxxzzzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
