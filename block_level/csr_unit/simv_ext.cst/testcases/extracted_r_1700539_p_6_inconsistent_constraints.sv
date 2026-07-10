class c_1700539_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700539_6;
    c_1700539_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z001xz1zz0x1x0x10000z10z1x111x1zxzzzzxzxzxzxxzzxzxxxxxzzxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
