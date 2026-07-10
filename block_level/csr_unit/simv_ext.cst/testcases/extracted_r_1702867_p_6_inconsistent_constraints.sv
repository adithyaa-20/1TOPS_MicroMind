class c_1702867_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702867_6;
    c_1702867_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzxx10001zxx0xzx0x11z1z010100xxzxxzxzzzzxzxzzxzzxzxxzxxxxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
