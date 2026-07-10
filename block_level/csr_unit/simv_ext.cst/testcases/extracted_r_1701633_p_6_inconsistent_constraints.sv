class c_1701633_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701633_6;
    c_1701633_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0zz1xzzxz101z110010xzzzx1101x0xxzxxxxxxzzzzxxzzzxxxxxxxzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
