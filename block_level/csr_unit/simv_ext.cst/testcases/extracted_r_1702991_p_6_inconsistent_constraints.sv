class c_1702991_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702991_6;
    c_1702991_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxx11xxxz01z0x00xz1zzz0xx100xx10xxzzxxzzzxzzxzzxzzzzxzxxzzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
