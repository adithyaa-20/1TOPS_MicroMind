class c_1700984_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700984_6;
    c_1700984_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1000z0x0x10xz110zxx0x0xz111x0x1zzzzxzxzxxxzxzxzzxzxzzxxzxxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
