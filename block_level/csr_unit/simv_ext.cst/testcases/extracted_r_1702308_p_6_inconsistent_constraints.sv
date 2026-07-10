class c_1702308_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702308_6;
    c_1702308_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0001xxx11z0zz0z1xz10z1zxxx101100xzzxzzxxzzxzzzxzxzzzzzxzzxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
