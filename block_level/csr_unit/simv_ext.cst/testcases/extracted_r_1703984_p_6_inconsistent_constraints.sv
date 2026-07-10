class c_1703984_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703984_6;
    c_1703984_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1x00x000xx1xzxxzxxx10x1z0111z0zxxxxzzxzzzxxxxzzxxxzzxxxxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
