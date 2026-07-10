class c_1701907_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701907_6;
    c_1701907_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01xx01z100xzx1z10x0xxzzx1111x0zzzzzxzzzxxzxzzzzxzxxxxxzxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
