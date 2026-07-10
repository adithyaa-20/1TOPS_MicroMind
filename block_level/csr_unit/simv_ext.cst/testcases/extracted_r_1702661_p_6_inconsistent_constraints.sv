class c_1702661_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702661_6;
    c_1702661_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z010xxzz10xx11z10xz1001z0x1zx1x1xxzxxzxzxzzxxxxxzzxzzxxzzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
