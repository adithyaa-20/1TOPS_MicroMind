class c_1704099_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704099_6;
    c_1704099_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz11z0zxxx11xzx0zzz0111zxz1x11zzxzzzxzxxxzzzzzzxxzxxxxxzzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
