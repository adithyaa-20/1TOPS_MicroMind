class c_51_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_51_5;
    c_51_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1011x1z00zx0z01zxx01010xzx000011xxxxzzxzxxzxzzzxzzzxxxxxxzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
