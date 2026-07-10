class c_1704540_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704540_6;
    c_1704540_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xx11x110110z100x00z0zz1z111x00xxzzxxxzxzzzxzxzxzxxxzxxxzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
