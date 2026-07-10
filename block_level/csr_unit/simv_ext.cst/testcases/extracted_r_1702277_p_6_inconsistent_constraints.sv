class c_1702277_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702277_6;
    c_1702277_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xxx1z1010x1zx0zx1x1z1101x0xxx00zzxzzzzzxzzxxxxxzxzzxzxxxxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
