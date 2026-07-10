class c_1701491_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701491_6;
    c_1701491_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z0x0110z100zz0z111x11x01zz100xxzzxzxxxxzzxzxzxzxxzzzzzxxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
