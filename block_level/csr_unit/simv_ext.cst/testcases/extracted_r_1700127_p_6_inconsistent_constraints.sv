class c_1700127_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700127_6;
    c_1700127_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz00x0xz0x1zzx0x01x1xzzzz110zx0zxzxzxxxzzxzzzxzzzzxzzxzxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
