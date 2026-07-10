class c_1704132_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704132_6;
    c_1704132_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz01z1z011z1zx100zx11z0010zxx010xxzxzzzzxxzxzxzzzzxxxxzzxxzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
