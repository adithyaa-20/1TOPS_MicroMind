class c_1702648_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702648_6;
    c_1702648_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xz0z01z10xxz1zxz10z0x0x100001zxxzzxzxzxzxzxzzxzzxxzzzzxxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
