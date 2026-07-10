class c_1704479_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704479_6;
    c_1704479_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xzxzz110x00101x110zxx1011xz1zzxzzzxzzzxxzzzxzxzxxxxzzzzzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
