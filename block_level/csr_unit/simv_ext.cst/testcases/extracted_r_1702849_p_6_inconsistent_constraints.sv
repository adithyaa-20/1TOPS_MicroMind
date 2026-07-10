class c_1702849_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702849_6;
    c_1702849_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx1x0xz1xxx1zx1zx111xx00x01z00xzzxxxxxxxzzzzzxxxxzzzxzzxzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
