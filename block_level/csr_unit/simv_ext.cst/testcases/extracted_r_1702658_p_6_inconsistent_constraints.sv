class c_1702658_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702658_6;
    c_1702658_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zx11101z1zxxxx101zz01z11x1101zxxzzzzzxzxxxxzzxzxxzxxzzxxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
