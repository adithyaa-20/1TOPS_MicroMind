class c_1704774_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704774_6;
    c_1704774_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxzz110x001zx11xz0010z0xzx0xx11zzxzxzzzzzxzzxzzxxzzzzxzzzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
