class c_1704393_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704393_6;
    c_1704393_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zz1x00z0zx1110z1z0z001xz1x011zxzxxxxzxzxxzxxxzxxzzzxxxxxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
