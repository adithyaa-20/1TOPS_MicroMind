class c_1702476_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702476_6;
    c_1702476_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz1z10x1z1zx0x10xzz1x0zx10111xzzzzxxxxzxxxzxzzzxxzxxxxxzzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
