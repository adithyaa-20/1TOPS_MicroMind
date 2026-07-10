class c_1701522_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701522_6;
    c_1701522_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz101z1xxzxx110x111zzzzz01z11zzxzzzzzzzzxzzxzxxxzxxzxxzzzxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
