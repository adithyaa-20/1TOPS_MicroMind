class c_1702267_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702267_6;
    c_1702267_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01z0x0z0110xx00z0000xz110z1zzzzzzzxxxzzzzxxxzxzzzxzzxzxzxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
