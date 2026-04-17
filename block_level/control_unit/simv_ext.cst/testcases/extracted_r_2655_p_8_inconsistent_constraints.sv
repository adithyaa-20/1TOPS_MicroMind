class c_2655_8;
    int f3 = 1;
    rand bit[6:0] cu_op_code; // rand_mode = ON 
    rand bit[2:0] cu_fn_3; // rand_mode = ON 

    constraint c_jalr_fn3_this    // (constraint_mode = ON) (ControlUnit_seq_item.sv:215)
    {
       (cu_op_code == 7'h67) -> (cu_fn_3 == 3'h0);
    }
    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (ControlUnit_seq.sv:1900)
    {
       (cu_op_code == 7'h67);
       (cu_fn_3 == f3);
    }
endclass

program p_2655_8;
    c_2655_8 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1zx00xx0x111z01z101xxz1x0x01z0zzzxxxzzxzxxzzzxzzzzxzxxzzxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
