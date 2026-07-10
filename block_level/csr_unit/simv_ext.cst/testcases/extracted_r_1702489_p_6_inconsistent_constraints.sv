class c_1702489_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702489_6;
    c_1702489_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzzz0x0x0x10001zxxz0xz0zz1x01xzxzxzzxxzzzxxxzxxzzxzzxzxzzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
