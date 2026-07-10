class c_1700122_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700122_6;
    c_1700122_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxx01xx0zx10z01x1xz1111100000xxzzxxzxxxzzzxzzzzzxzzzxxxxzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
