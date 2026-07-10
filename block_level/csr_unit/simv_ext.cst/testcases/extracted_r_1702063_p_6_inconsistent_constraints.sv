class c_1702063_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702063_6;
    c_1702063_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx0x1xxz111x010z101z0xzxz100xx0zzzzzzzzxxzxxzxzzxzzzxxzzxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
