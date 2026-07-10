class c_1700299_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700299_6;
    c_1700299_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z1110z01z01001xz010xx00xx1xxx0xxzzxxxxxxzxzzxzzzxxxxxzzxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
