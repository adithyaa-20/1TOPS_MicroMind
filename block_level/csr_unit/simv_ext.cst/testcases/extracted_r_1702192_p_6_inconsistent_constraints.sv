class c_1702192_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702192_6;
    c_1702192_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x011z1zzzx11zx01z10x1x1x1xz1zzzxzzzxzzxxxzzxxxzxxxxxxzxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
