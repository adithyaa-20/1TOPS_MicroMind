class c_1703876_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703876_6;
    c_1703876_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1110x11z00zx01010z0z0000011x0z0zxxzxzxxxxzzxzxxxxxzxxxxxxxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
