class c_1700609_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700609_6;
    c_1700609_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00101x0x0xz10x1x0010x1z0xzxz0x1zxxxxxzzxxzxzzxxzxxxxzxxxxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
