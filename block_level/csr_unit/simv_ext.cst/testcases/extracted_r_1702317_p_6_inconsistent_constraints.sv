class c_1702317_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702317_6;
    c_1702317_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xx1000xz0x00x1z000xxz00xzz1x10xzxxxzzxzxzxxxxxzzxzzxzxxxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
