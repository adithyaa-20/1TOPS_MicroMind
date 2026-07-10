class c_1704248_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704248_6;
    c_1704248_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100zz0z00z0x1101zx00x1zx00zz1z0xxzzxzxzzzxxzxxxxxxzzzzxxxxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
