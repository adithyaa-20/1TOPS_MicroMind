class c_1700682_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700682_6;
    c_1700682_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1xx0zx1z1z01z110z1z111z1zzz011zzxxxzzzxzxzzxzzxxxxzzzxzxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
