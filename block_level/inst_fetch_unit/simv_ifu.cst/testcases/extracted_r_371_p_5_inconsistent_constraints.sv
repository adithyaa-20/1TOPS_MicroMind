class c_371_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_371_5;
    c_371_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z01010111xx001x0x1z00x11xxx1xxxzxzxxxzxxxzzzxxxzzxxzxxxzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
