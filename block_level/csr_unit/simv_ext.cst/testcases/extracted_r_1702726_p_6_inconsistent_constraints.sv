class c_1702726_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702726_6;
    c_1702726_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z111z01z01xz011x1x1zz1xz10x0zzzxxzxzxxxxxxzxxxzxxxxzzzzzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
